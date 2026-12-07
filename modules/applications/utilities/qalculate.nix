{
  den.aspects.qalculate = {
    nixos = { pkgs, ... }: {
      environment.systemPackages = with pkgs; [
        qalculate-qt
        libqalculate
      ];
    };

    homeManager = {
      launchBinds.calculator = {
        key = "XF86Calculator";
        title = "Open Calculator";
        command = "qalculate-qt";
      };
    };
  };
}
