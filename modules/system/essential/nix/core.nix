{ inputs, self, ... }: {
  den = {
    schema.home = { home, ... }: { pkgs = self.legacyPackages.${home.system}; };

    aspects.essential = {
      homeManager =
        {
          lib,
          pkgs,
          osConfig ? null,
          ...
        }:
        {
          # Em host NixOS o nh já vem do programs.nh do sistema.
          home.packages = lib.optional (osConfig == null) pkgs.nh;

          # Só comandos legados sem flake (nix-shell -p, nix-env); `nix run nixpkgs#pkg` segue puro e recusa unfree.
          xdg.configFile."nixpkgs/config.nix".text = ''
            { allowUnfree = true; }
          '';
        };

      nixos = {
        imports = [ inputs.home-manager.nixosModules.default ];
        nixpkgs.config.allowUnfree = true;
        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          backupFileExtension = "hm-bak";
          overwriteBackup = true;
        };
      };
    };
  };
}
