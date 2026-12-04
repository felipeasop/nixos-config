{
  den.aspects.amd-graphics = {
    nixos = { pkgs, ... }: {
      hardware.amdgpu = {
        initrd.enable = true;
        overdrive.enable = true;
      };

      services.lact.enable = true;

      environment.systemPackages = with pkgs; [
        vulkan-tools
        mesa-demos
        libva-utils
      ];
    };
  };
}
