{ inputs, ... }: {
  flake-file.inputs.treefmt-nix = {
    url = "github:numtide/treefmt-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  imports = [ inputs.treefmt-nix.flakeModule ];

  perSystem = _: {
    treefmt = {
      projectRootFile = "flake.nix";

      programs = {
        nixfmt = {
          enable = true;
          excludes = [ "**/_hardware.nix" ];
        };
        deadnix.enable = true;
        statix = {
          enable = true;
          excludes = [ "**/_hardware.nix" ];
        };
        shfmt.enable = true;
      };
    };
  };
}
