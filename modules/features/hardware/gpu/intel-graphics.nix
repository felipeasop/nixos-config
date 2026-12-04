{
  den.aspects.intel-graphics = {
    nixos = { pkgs, ... }: {
      hardware.graphics.extraPackages = with pkgs; [
        intel-media-driver # Broadwell em diante (iHD)
        intel-vaapi-driver # até Coffee Lake (i965)
      ];
    };
  };
}
