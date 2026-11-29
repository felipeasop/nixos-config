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
        firefox

        # DEs / WMs
        # lxqt
        niri-stack

        { nixos = import ./_hardware.nix; }
      ];

      nixos = {
        hardware.enableRedistributableFirmware = true;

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
