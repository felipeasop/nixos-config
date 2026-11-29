{ lib, ... }:
let
  stateVersion = lib.mkOption {
    type = lib.types.str;
    description = "Versão em que o host ou a home foi instalada; não mudar depois.";
  };
in
{
  den = {
    schema = {
      host.options = { inherit stateVersion; };
      home.options = { inherit stateVersion; };
    };

    aspects = {
      state-version = { host, ... }: {
        nixos = {
          system.stateVersion = host.stateVersion;
        };
      };

      # Usuário de host NixOS: a home segue a versão do host.
      user-state-version = {
        homeManager =
          {
            lib,
            osConfig ? null,
            ...
          }:
          lib.mkIf (osConfig != null) {
            home.stateVersion = osConfig.system.stateVersion;
          };
      };

      home-state-version = { home, ... }: {
        homeManager = {
          home.stateVersion = home.stateVersion;
        };
      };
    };
  };
}
