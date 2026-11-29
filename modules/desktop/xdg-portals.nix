{
  den.aspects.xdg-portals = {
    nixos = { pkgs, ... }: {
      # Sem `config.common`: o portals.conf em /etc venceria o kde-portals.conf do Plasma.
      xdg.portal = {
        enable = true;
        extraPortals = with pkgs; [
          xdg-desktop-portal-gtk
          kdePackages.xdg-desktop-portal-kde
        ];
      };

      environment.systemPackages = with pkgs; [
        kdePackages.kde-gtk-config
        nwg-look
      ];
    };
  };
}
