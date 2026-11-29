{ den, ... }: {
  den.aspects.dev = {
    includes = with den.aspects; [
      # CLI / QOL
      direnv
      fastfetch
      cli
      tmux

      # Terminal emulator
      kitty
      foot

      # Version control
      git
      jujutsu
      lazygit

      # Editors / IDEs
      nvim
      zed-editor
    ];
  };
}
