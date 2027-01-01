# Archpkgs
Archlinux packages nixified.

## Config
To run without needing a config, see [last](#last).

The bellow is an example of archpkgs being configured in a `flake.nix`, needs alteration for other use cases.
```nix
{
    description = "A very basic flake";

    inputs = {
        archpkgs.url="github:altermo/archpkgs";
    };

    outputs = {archpkgs, ...}: archpkgs {
        # Path to archlinux databases
        # (Currently there's no builtin system to "update" the databases to latest, so need to do that manually or create own system...)
        # (In the bellow example, we use the 2027-01-01 core and extra databases)
        db.core.path=builtins.fetchurl {url="https://archive.archlinux.org/repos/2027/01/01/core/os/x86_64/core.db";sha256="sha256-uWn/AUV2zJQc3QFbtrC1PpToki0oz81iFuCSzOUOxfs=";};
        db.extra.path=builtins.fetchurl {url="https://archive.archlinux.org/repos/2027/01/01/extra/os/x86_64/extra.db";sha256="sha256-QZjrTe5lt0r/mYde8SaH8zi77K66h119erui0ECgt54=";};

        # Mirrors to use
        # (See https://wiki.archlinux.org/title/Mirrors for more info)
        # (NOTE: It is highly recomended to have a system use the latest databases when setting this option, as normal mirrors only contain the latest packages)
        mirrors=[
        ];

        # Archive mirrors to use (fallback when a archlinux package not in normal mirrors)
        # (See https://wiki.archlinux.org/title/Arch_Linux_Archive for more info)
        # (Bellow is the recomended archive mirrors (as of 2027-01-01))
        archiveMirrors=[
            "https://archive.archlinux.org/packages/.all"
            "https://umea.archive.pkgbuild.com/packages/.all"
        ];
    };
}


```
## Usage
- `(archpkgs {...}).{package}`: archlinux package
- `(archpkgs {...}).env.{package}`: archlinux package with all its dependencies
- `(archpkgs {...}).env({package1} {package2} {...})`: archlinux packages with all their dependencies
- `(archpkgs {...}).db.{database}`: archlinux database
For usage with nix-cli, see [last](#last)

## last
[Last](./last/flake.nix) is a preconfigured non-deterministic sub-flake which is for to be able to use archpkgs with the nix-cli.
### Example of usage of last:
- `nix build --no-write-lock-file github:altermo/archpkgs?dir=last#env.base`: [base](https://archlinux.org/packages/core/any/base) with all dependencies
- `nix build --no-write-lock-file github:altermo/archpkgs?dir=last#tar`: [tar](https://archlinux.org/packages/core/x86_64/tar)
- `nix build --no-write-lock-file github:altermo/archpkgs?dir=last#db.core`: The archlinux core database
