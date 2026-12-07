{ den, ... }: {
  den.aspects.dev = {
    includes = with den.aspects; [
      # CLI / QOL
      direnv
      fastfetch
      cli
      system-monitor

      # Terminal emulator
      foot

      # Version control
      git
      jujutsu
      lazygit
      gh
    ];
  };
}
