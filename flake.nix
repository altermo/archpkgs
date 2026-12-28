{
  description = "ArchPkgs: Archlinux packages via Nix";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = {self, nixpkgs}: let
    pkgs=nixpkgs.legacyPackages.x86_64-linux;
    dbPath2dbDir=name: dbTarPath: pkgs.runCommand "archpkgs-${name}-db-dir" {} ''
    mkdir -p $out
    tar xf ${dbTarPath} --directory $out
    '';
    dbOpt2dbDir=name: dbOpt: assert dbOpt?path; dbPath2dbDir name dbOpt.path;
    generateOutput=args: let
      db = builtins.mapAttrs dbOpt2dbDir args.db;
      index = builtins.fromJSON (builtins.readFile (pkgs.runCommand "archpkgs-index.json" {
          nativeBuildInputs=[pkgs.python3];
        } ''
        python ${./generate_index.py} $out ${pkgs.lib.escapeShellArg (builtins.toJSON db)}
        ''));
      mirrorFormat = repo: arch: filename: url:
        "${builtins.replaceStrings ["$repo" "$arch"] [repo arch] url}/${filename}";
      archive = builtins.mapAttrs (name: entry: pkgs.fetchurl {
          name="archpkgs-${name}-archive";
          urls=map (mirrorFormat entry.repo "x86_64" entry.filename) (args.mirrors++args.archiveMirrors);
          hash="sha256:"+entry.sha256sum;
        }) index.entries;
      buildRaw=name:
        pkgs.runCommand "${name}-${index.entries.${name}.version}" {nativeBuildInputs=[pkgs.zstd];} ''
        mkdir -p $out
        tar xf ${archive.${name}} --directory $out
        '';
      envBuilder=(names:
      let
        recusrivedeps=let
          flattendeps=deps: tododeps: if (builtins.length tododeps)==0 then deps else
            let
              newdepsraw=index.entries.${builtins.head tododeps}.depends;
              newdepsnofilter=map (name: let
                namenover=builtins.head (builtins.match "([^>=]+)=?.*" name);
                in if builtins.hasAttr namenover index.entries then namenover
                else (builtins.head index.providers.${namenover})) newdepsraw;
              newdeps=pkgs.lib.lists.unique (builtins.filter (x: !(builtins.elem x deps)) newdepsnofilter);
            in
            flattendeps (deps++newdeps) ((builtins.tail tododeps)++newdeps)
          ;
          names_=pkgs.lib.lists.unique names;
        in flattendeps names_ names_;
      in
         ''
        mkdir -p $out
        mkdir -p $out/.install/
        mkdir -p $out/.deps/
        ${builtins.concatStringsSep "\n" (map (x: ''
          find ${x} -type d -not -path '${x}/.*' -printf "%P\0"|xargs -0 -P0 -I{} mkdir -p $out/{}
          find ${x} -type l -not -path '${x}/.*' -printf "%P\0"|xargs -0 -P0 -I{} cp -P ${x}/{} $out/{}
          find ${x} -type f -not -path '${x}/.*' -printf "%P\0"|xargs -0 -P0 -I{} ln -s ${x}/{} $out/{}
          ln -s ${x} $out/.deps/${x.name}
          test -f ${x}/.INSTALL&&ln -s ${x}/.INSTALL $out/.install/${x.name}.sh||true
        '') (map buildRaw recusrivedeps))}
        ''
      );
      buildRawEnv=(names: pkgs.runCommand "archpkgs-env" {} (envBuilder names));
    in {
      inherit db;
      raw=builtins.mapAttrs (name: _: buildRaw name) archive;
      rawEnv=builtins.mapAttrs (name: _: buildRawEnv [name]) archive //{__functor=buildRawEnv;};
    };
    in {
      __functor = self: generateOutput;
    };
}
