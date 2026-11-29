# O que todo host, usuário e home recebe por padrão (ver AGENTS.md).
{ den, lib, ... }: {
  den = {
    # Adota já o fim da transição do Den (2027-01-01): só valem batteries incluídas.
    migrations.user-host-content.acknowledged = true;

    default.includes = with den.aspects; [
      den.batteries.define-user
      essential
      git
      xdg-base-dirs
    ];

    schema = {
      home.includes = with den.aspects; [
        home-state-version
        stylix
        {
          homeManager = {
            targets.genericLinux.enable = true;
          };
        }
      ];

      host.includes = with den.aspects; [
        den.batteries.hostname
        den.batteries.user-aspects
        state-version
        audio
        graphical
        default-browser
        default-terminal
        default-editor
        default-file-manager
        unrar
        qalculate
        multimedia
        bootloader
        kernel
        kernel-tuning
        gpu
        flatpak
        ssh
      ];

      user = {
        classes = lib.mkDefault [ "homeManager" ];
        includes = with den.aspects; [
          den.batteries.host-aspects
          user-state-version
        ];
      };
    };
  };
}
