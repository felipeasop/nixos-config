{
  config,
  den,
  lib,
  ...
}:
let
  terminals = config.default-apps.terminal;
in
{
  options.default-apps.terminal = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.submodule {
        options.desktopId = lib.mkOption { type = lib.types.str; };
      }
    );
    default = { };
    description = "Terminais que podem ser o principal; cada um se cadastra no próprio arquivo.";
  };

  # Inclui o terminal e o torna o que o xdg-terminal-exec abre.
  config.den.batteries.default-terminal =
    name:
    let
      terminal =
        terminals.${name} or (throw "default-terminal: ${name} não está em default-apps.terminal");
    in
    {
      name = "default-terminal(${name})";
      includes = [ den.aspects.${name} ];
      homeManager = {
        xdg.terminal-exec = {
          enable = true;
          settings.default = [ terminal.desktopId ];
        };

        launchBinds.terminal = {
          key = "Mod+Return";
          title = "Open Terminal";
          command = "xdg-terminal-exec";
        };
      };
    };
}
