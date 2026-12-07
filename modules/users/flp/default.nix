{ den, inputs, ... }:
let
  identity = {
    name = "felipeasop";
    email = "flpasop27@gmail.com";
  };
  avatar = builtins.path {
    path = "${inputs.self}/assets/avatar/margarida.jpg";
    name = "margarida.jpg";
  };
  wallpapers = builtins.path {
    path = "${inputs.self}/assets/wallpaper";
    name = "wallpaper";
  };
in
{
  den = {
    # Define versão apenas do home standalone
    homes.x86_64-linux.flp.stateVersion = "26.05";

    aspects.flp = {
      includes = with den.aspects; [
        den.batteries.primary-user
        (den.batteries.user-shell "fish")
        (den.batteries.default-terminal "kitty")
        (den.batteries.default-editor {
          terminal = "nvim";
          graphical = "zed-editor";
        })
        (den.batteries.default-file-manager {
          terminal = "yazi";
          graphical = "dolphin";
        })
        ly

        dev

        fish
        bash
        starship
        claude-code

        onlyoffice
        thunderbird
        unrar
        qalculate
        multimedia
      ];

      homeManager = {
        home.file.".face".source = avatar;
        wallpaper.directory = wallpapers;

        programs = {
          git = {
            enable = true;
            settings.user = identity;
          };
          jujutsu.settings.user = identity;
        };
      };

      # O SDDM não lê a home do usuário; busca o avatar em AccountsService/icons/<usuário>.
      nixos = {
        systemd.tmpfiles.rules = [ "L+ /var/lib/AccountsService/icons/flp - - - - ${avatar}" ];
      };
    };
  };
}
