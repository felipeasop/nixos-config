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
      kernel = "latest";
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
        scx

        solaar-m650l

        firefox
        zen-browser

        kde
        niri-stack
        umbriel-stack

        desktop-apps

        { nixos = import ./_hardware.nix; }
      ];

      nixos =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        {
          # Por id: com dois discos, /dev/sdX pode trocar entre boots.
          boot.loader.grub.devices = [ "/dev/disk/by-id/ata-SanDisk_SSD_PLUS_1000GB_24045R803048" ];

          # Na tomada, sem economia de energia no link SATA nem HD parando: tira a latência de acordar.
          services.udev.extraRules = ''
            ACTION=="add", SUBSYSTEM=="scsi_host", KERNEL=="host*", ATTR{link_power_management_supported}=="1", ATTR{link_power_management_policy}=="*", ATTR{link_power_management_policy}="max_performance"
            ACTION=="add|change", KERNEL=="sd[a-z]", ATTR{queue/rotational}=="1", ENV{ID_USB_DRIVER}=="", ENV{ID_BUS}=="ata", RUN+="${pkgs.hdparm}/bin/hdparm -B 254 -S 0 /dev/%k"
          '';

          # Só zram: o swap no SSD SATA causou travadas de segundos no teste de pressão de memória.
          swapDevices = lib.mkForce [ ];

          # RX 570 (Polaris): undervolt e curva da ventoinha pelo LACT. max_voltage é o teto do último estado e limita os anteriores.
          # YAML à mão: o formato do Nix gera chaves de texto ('40') e o LACT exige inteiros na curva.
          environment.etc."lact/config.yaml".text = ''
            version: 7
            daemon:
              log_level: info
              admin_group: wheel
            gpus:
              1002:67DF-148C:2379-0000:01:00.0:
                max_voltage: 1050
                fan_control_enabled: true
                fan_control_settings:
                  mode: curve
                  temperature_key: edge
                  interval_ms: 500
                  spindown_delay_ms: 5000
                  change_threshold: 2
                  curve:
                    40: 0.2
                    55: 0.3
                    65: 0.45
                    75: 0.7
                    82: 1.0
          '';
          systemd.services.lactd.restartTriggers = [ config.environment.etc."lact/config.yaml".text ];
        };
    };
  };
}
