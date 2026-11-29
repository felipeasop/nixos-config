{
  den.aspects.wallpaper = {
    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        cfg = config.wallpaper;
      in
      {
        options.wallpaper = {
          directory = lib.mkOption {
            type = lib.types.nullOr lib.types.path;
            default = null;
            description = "Pasta de onde sai o papel de parede sorteado a cada boot.";
          };
          current = lib.mkOption {
            type = lib.types.str;
            readOnly = true;
            default = "${config.xdg.stateHome}/wallpaper/current";
            description = "Link para o papel de parede sorteado neste boot, lido por todos os ambientes.";
          };
        };

        config = lib.mkIf (cfg.directory != null) {
          systemd.user.services.wallpaper-pick = {
            Unit = {
              Description = "Sorteia o papel de parede deste boot";
              Before = [ "graphical-session-pre.target" ];
            };
            Service = {
              Type = "oneshot";
              ExecStart = lib.getExe (
                pkgs.writeShellApplication {
                  name = "wallpaper-pick";
                  runtimeInputs = with pkgs; [
                    coreutils
                    findutils
                  ];
                  text = ''
                    # O $XDG_RUNTIME_DIR some no desligamento: um sorteio por boot.
                    marker="$XDG_RUNTIME_DIR/wallpaper-picked"
                    [[ -e $marker ]] && exit 0

                    mapfile -t images < <(find -L ${cfg.directory} -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \))
                    (( ''${#images[@]} )) || exit 0

                    mkdir -p "$(dirname ${cfg.current})"
                    ln -sfn "''${images[RANDOM % ''${#images[@]}]}" ${cfg.current}
                    touch "$marker"
                  '';
                }
              );
            };
            Install.WantedBy = [ "default.target" ];
          };
        };
      };
  };
}
