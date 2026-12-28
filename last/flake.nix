{
  description = "\"Just run it\" configuration for ArchPkgs";

  inputs = {
    archpkgs.url="../";
    core-db.url="file+https://archive.archlinux.org/repos/last/core/os/x86_64/core.db";
    core-db.flake=false;
    extra-db.url="file+https://archive.archlinux.org/repos/last/extra/os/x86_64/extra.db";
    extra-db.flake=false;
  };

  outputs = {core-db, extra-db, archpkgs, ...}: archpkgs {
    db.core.path=core-db;
    db.extra.path=extra-db;
    mirrors=[];
    archiveMirrors=[
      "https://archive.archlinux.org/packages/.all"
      "https://umea.archive.pkgbuild.com/packages/.all"
    ];
  };
}
