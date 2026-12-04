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

      nixos = {
        # A confirmar na máquina: `lspci -D | grep -iE 'vga|3d'` (0000:00:02.0 vira "PCI:0@0:2:0").
        hardware.nvidia.prime = {
          intelBusId = "PCI:0@0:2:0";
          nvidiaBusId = "PCI:1@0:0:0";
        };

        # Raptor Lake detecta split lock; a mitigação desacelera jogos via Proton.
        # Conferir `dmesg | grep split_lock`.
        boot.kernel.sysctl."kernel.split_lock_mitigate" = 0;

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
