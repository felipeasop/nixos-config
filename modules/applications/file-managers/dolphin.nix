{
  default-apps.file-manager.graphical.dolphin = {
    command = "dolphin";
    desktopId = "org.kde.dolphin.desktop";
  };

  den.aspects.dolphin = {
    homeManager = { pkgs, ... }: {
      home.packages = [ pkgs.kdePackages.dolphin ];
    };
  };
}
