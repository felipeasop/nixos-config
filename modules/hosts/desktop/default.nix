{ den, ... }:
let
  system = "x86_64-linux";
  hostName = "desktop";
  userName = "flp";
in
{
  den = {
    hosts.${system}.${hostName} = {
      stateVersion = "26.05";
      bootloader = "grub";
      kernel = "cachy";
      browser = "zen-browser";
      terminal = "kitty";
      editor = {
        terminal = "nvim";
        graphical = "zed-editor";
      };
      file-manager = {
        terminal = "yazi";
        graphical = "dolphin";
      };
      gpus = [ "amd" ];
      ssh.deployKey = ./deploy.pub;
      users.${userName} = { };
    };

    aspects.${hostName} = {
      includes = with den.aspects; [
        solaar-m650l

        firefox
        zen-browser

        kde
        niri-stack
        umbriel-stack

        desktop-apps

        { nixos = import ./_hardware.nix; }
      ];

      nixos = { lib, ... }: {
        # Por id: com dois discos, /dev/sdX pode trocar entre boots.
        boot.loader.grub.devices = [ "/dev/disk/by-id/ata-SanDisk_SSD_PLUS_1000GB_24045R803048" ];

        # Só zram: o swap no SSD SATA causou travadas de segundos no teste de pressão de memória.
        swapDevices = lib.mkForce [ ];
      };
    };
  };
}
