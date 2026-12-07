{
  den.aspects.xfce = {
    nixos = { pkgs, ... }: {
      services = {
        xserver = {
          enable = true;
          excludePackages = [ pkgs.xterm ];
          desktopManager.xfce.enable = true;
        };

        # O X11 não lê o click-method do niri.
        libinput.touchpad.clickMethod = "clickfinger";
      };

      environment.systemPackages = with pkgs; [
        xfce4-whiskermenu-plugin
        xfce4-docklike-plugin
      ];
    };

    homeManager =
      { config, lib, ... }:
      let
        # Mesma sintaxe dos compositores, traduzida para os aceleradores do Xfce.
        xfceKey =
          key:
          let
            parts = lib.splitString "+" key;
            mods = {
              Mod = "<Super>";
              Shift = "<Shift>";
              Ctrl = "<Primary>";
              Alt = "<Alt>";
            };
            last = lib.last parts;
          in
          lib.concatMapStrings (m: mods.${m}) (lib.init parts)
          + (if lib.stringLength last == 1 then lib.toLower last else last);
      in
      {
        stylix.targets.xfce.enable = true;

        xfconf.settings = {
          # O xfsettingsd sobrepõe o tema de ícones do GTK com este.
          xsettings = lib.mkIf (config.gtk.iconTheme != null) {
            "Net/IconThemeName" = config.gtk.iconTheme.name;
          };

          # Sem override, o Xfce troca a seção custom pelos atalhos padrão.
          xfce4-keyboard-shortcuts = {
            "commands/custom/override" = true;
          }
          // lib.mapAttrs' (
            _: bind: lib.nameValuePair "commands/custom/${xfceKey bind.key}" bind.command
          ) config.launchBinds;
        };
      };
  };
}
