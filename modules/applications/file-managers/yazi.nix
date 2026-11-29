{
  default-apps.file-manager.terminal.yazi.command = "xdg-terminal-exec yazi";

  den.aspects.yazi = {
    homeManager = {
      stylix.targets.yazi.enable = true;

      programs.yazi.enable = true;
    };
  };
}
