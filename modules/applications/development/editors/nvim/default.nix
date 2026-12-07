{
  default-apps.editor.terminal.nvim.command = "nvim";

  den.aspects.nvim = {
    homeManager = {
      stylix.targets.neovim.enable = true;

      programs.neovim.enable = true;
    };
  };
}
