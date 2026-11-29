{
  den.aspects.grub = {
    nixos = {
      stylix.targets.grub.enable = true;

      boot.loader.grub = {
        enable = true;
        configurationLimit = 10;
        # useOSProber = true;
      };
    };
  };
}
