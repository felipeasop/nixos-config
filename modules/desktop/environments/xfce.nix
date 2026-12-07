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

    homeManager = { config, lib, ... }: {
      stylix.targets.xfce.enable = true;

      # O xfsettingsd sobrepõe o tema de ícones do GTK com este.
      xfconf.settings.xsettings = lib.mkIf (config.gtk.iconTheme != null) {
        "Net/IconThemeName" = config.gtk.iconTheme.name;
      };
    };
  };
}
