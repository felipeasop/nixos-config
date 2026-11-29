{
  default-apps.editor.terminal.nvim = {
    command = "nvim";
    program = "neovim";
  };

  den.aspects.nvim = {
    homeManager = {
      stylix.targets.neovim.enable = true;

      programs.neovim.enable = true;
    };
  };
}
