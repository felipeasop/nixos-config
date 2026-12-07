{ den, ... }:
let
  system = "x86_64-linux";
  hostName = "aspire";
  userName = "flp";
in
{
  den = {
    hosts.${system}.${hostName} = {
      stateVersion = "26.05";
      bootloader = "systemd-boot";
      kernel = "latest";
      gpus = [ "intel" ];
      ssh.hostKey = ./ssh_host_ed25519_key.pub;
      users.${userName} = { };
    };

    aspects.${hostName} = {
      includes = with den.aspects; [
        laptop
        printing

        (den.batteries.default-browser "firefox")

        steam

        # DEs / WMs
        ly
        xfce
        niri-stack

        { nixos = import ./_hardware.nix; }
      ];

      nixos = {
        fonts.fontconfig.subpixel.rgba = "rgb";

        swapDevices = [
          {
            device = "/swapfile";
            size = 4096;
          }
        ];
      };
    };
  };
}
