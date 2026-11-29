{ den, ... }: {
  den.aspects.dev = {
    includes = with den.aspects; [
      # CLI / QOL
      direnv
      fastfetch
      cli

      # Terminal emulator
      kitty
      foot

      # Version control
      git
      jujutsu
      lazygit
      gh

      # Editors / IDEs
      nvim
      zed-editor
    ];
  };
}
