{ den, ... }:
let
  system = "x86_64-linux";
  hostName = "nitro";
  userName = "flp";
in
{
  den = {
    hosts.${system}.${hostName} = {
      stateVersion = "26.05";
      bootloader = "systemd-boot";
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
      gpus = [
        "intel"
        "nvidia"
      ];
      # Após `ssh-keygen -t ed25519` no nitro, copiar a pública para cá.
      # ssh.deployKey = ./deploy.pub;
      users.${userName} = { };
    };

    aspects.${hostName} = {
      includes = with den.aspects; [
        laptop
        scx
        zen-browser

        kde
        niri-stack
        desktop-apps

        { nixos = import ./_hardware.nix; }
      ];

      nixos = { config, ... }: {
        # A confirmar na máquina: `lspci -D | grep -iE 'vga|3d'` (0000:00:02.0 vira "PCI:0@0:2:0").
        hardware.nvidia.prime = {
          intelBusId = "PCI:0@0:2:0";
          nvidiaBusId = "PCI:1@0:0:0";
        };

        boot = {
          # Health mode da Acer: segura a carga em 80%.
          # Conferir `cat /sys/bus/wmi/drivers/acer-wmi-battery/health_mode` (1 = ligado).
          extraModulePackages = [ config.boot.kernelPackages.acer-wmi-battery ];
          kernelModules = [ "acer_wmi_battery" ];

          # Perfis térmicos e ventoinhas do ANV15-52 pelo acer_wmi (interface Predator V4).
          # Conferir `cat /sys/firmware/acpi/platform_profile_choices`; na BIOS 1.53 o mainline dá EIO.
          extraModprobeConfig = ''
            options acer_wmi predator_v4=1
            options acer_wmi_battery enable_health_mode=1
          '';

          # Raptor Lake detecta split lock; a mitigação desacelera jogos via Proton.
          # Conferir `dmesg | grep split_lock`.
          kernel.sysctl."kernel.split_lock_mitigate" = 0;
        };

        # Sem power-profiles-daemon, o --autopower do scx_lavd segue o EPP do auto-cpufreq.
        services.scx-loader.config.scheds.scx_lavd.auto_mode = [
          "--autopower"
          "--pinned-slice-us"
          "500"
        ];
      };
    };
  };
}
