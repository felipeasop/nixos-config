{
  config,
  den,
  lib,
  ...
}:
let
  editors = config.default-apps.editor;

  registry =
    options:
    lib.mkOption {
      type = lib.types.attrsOf (lib.types.submodule { inherit options; });
      default = { };
    };
in
{
  options.default-apps.editor = {
    terminal = registry {
      command = lib.mkOption { type = lib.types.str; };
    };
    graphical = registry {
      desktopId = lib.mkOption { type = lib.types.str; };
    };
  };

  # Inclui os dois editores: o de terminal vira $EDITOR e $VISUAL, o gráfico abre texto.
  config.den.batteries.default-editor =
    { terminal, graphical }:
    let
      lookup =
        role: name:
        editors.${role}.${name}
          or (throw "default-editor: ${name} não está em default-apps.editor.${role}");
    in
    {
      name = "default-editor(${terminal},${graphical})";
      includes = [
        den.aspects.${terminal}
        den.aspects.${graphical}
      ];
      homeManager = {
        home.sessionVariables = {
          EDITOR = (lookup "terminal" terminal).command;
          VISUAL = (lookup "terminal" terminal).command;
        };

        xdg.mimeApps = {
          enable = true;
          defaultApplications."text/plain" = (lookup "graphical" graphical).desktopId;
        };
      };
    };
}
