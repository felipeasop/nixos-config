let
  # Mesma política na limpeza semanal e no comando cleanup.
  cleanArgs = "--keep-since 7d --keep 3 --keep-one";
in
{
  den.aspects.essential = {
    nixos = { config, pkgs, ... }: {
      programs.nh = {
        enable = true;
        clean = {
          enable = true;
          extraArgs = cleanArgs;
          dates = "weekly";
        };
      };

      environment.systemPackages = [
        pkgs.nix-output-monitor

        # Limpeza sob demanda; argumentos extras vão para o nh clean
        # (cleanup --dry, cleanup --keep 1). Volumes do Podman ficam.
        (pkgs.writeShellApplication {
          name = "cleanup";
          runtimeInputs = [ config.programs.nh.package ];
          text = ''
            for arg in "$@"; do
              case "$arg" in -n | --dry) exec nh clean all ${cleanArgs} "$@" ;; esac
            done
            # Pede a senha uma vez e renova o sudo até o fim, sem timeout.
            sudo -v
            while sleep 60; do sudo -n -v || exit; done &
            trap 'kill "$!" 2>/dev/null || true' EXIT
            nh clean all ${cleanArgs} --optimise "$@"
            # Reescreve o bootloader com o default atual, tirando as entradas
            # das gerações apagadas.
            sudo /nix/var/nix/profiles/system/bin/switch-to-configuration boot
            if command -v flatpak >/dev/null; then
              flatpak uninstall --unused --noninteractive
            fi
            if command -v podman >/dev/null; then
              podman system prune -f
            fi
            cache="''${XDG_CACHE_HOME:-$HOME/.cache}"
            find "$cache" -xdev -type f -atime +30 -delete # 30 dias
            find "$cache" -xdev -mindepth 1 -type d -empty -delete
          '';
        })
      ];
    };

    homeManager = { config, ... }: {
      home.sessionVariables.NH_FLAKE = "${config.home.homeDirectory}/nixos-config";
    };
  };
}
