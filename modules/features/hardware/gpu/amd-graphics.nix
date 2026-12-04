{
  den.aspects.amd-graphics = {
    nixos = { pkgs, ... }: {
      hardware.amdgpu = {
        initrd.enable = true;
        overdrive.enable = true;
      };

      services.lact.enable = true;

      environment = {
        sessionVariables = {
          MESA_SHADER_CACHE_MAX_SIZE = "8G";
        };

        systemPackages = with pkgs; [
          vulkan-tools
          mesa-demos
          libva-utils
        ];
      };
    };
  };
}
