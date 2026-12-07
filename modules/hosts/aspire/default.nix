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
      browser = "firefox";
      terminal = "kitty";
      editor = {
        terminal = "nvim";
        graphical = "zed-editor";
      };
      file-manager = {
        terminal = "yazi";
        graphical = "dolphin";
      };
      gpus = [ "intel" ];
      ssh.hostKey = ./ssh_host_ed25519_key.pub;
      users.${userName} = { };
    };

    aspects.${hostName} = {
      includes = with den.aspects; [
        laptop
        printing

        firefox

        steam

        # DEs / WMs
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
