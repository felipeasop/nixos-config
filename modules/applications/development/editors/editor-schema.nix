{ config, lib, ... }:
let
  editors = config.default-apps.editor;

  # Aspecto incluído: liga programs.<program>, ou, sem essa opção, instala um pacote com esse nome.
  included =
    hmConfig: program:
    if hmConfig.programs ? ${program} then
      hmConfig.programs.${program}.enable
    else
      lib.any (p: lib.getName p == program) hmConfig.home.packages;

  registry =
    extraOptions:
    lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule (
          { name, ... }:
          {
            options = extraOptions // {
              program = lib.mkOption {
                type = lib.types.str;
                default = name;
                description = "Nome em programs.<nome> do Home Manager; sem essa opção, procura um pacote com esse nome em home.packages.";
              };
            };
          }
        )
      );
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

  config.den = {
    schema.host.options.editor = {
      terminal = lib.mkOption {
        type = lib.types.enum (lib.attrNames editors.terminal);
        description = "Editor de terminal entre os incluídos: $EDITOR e $VISUAL.";
      };
      graphical = lib.mkOption {
        type = lib.types.enum (lib.attrNames editors.graphical);
        description = "Editor gráfico entre os incluídos: abre arquivos de texto.";
      };
    };

    aspects.default-editor = { host, ... }: {
      provides.to-users = {
        homeManager =
          { config, ... }:
          let
            terminal = editors.terminal.${host.editor.terminal};
            graphical = editors.graphical.${host.editor.graphical};
          in
          {
            assertions = [
              {
                assertion = included config terminal.program;
                message = "editor.terminal = \"${host.editor.terminal}\", mas o aspecto ${host.editor.terminal} não foi incluído.";
              }
              {
                assertion = included config graphical.program;
                message = "editor.graphical = \"${host.editor.graphical}\", mas o aspecto ${host.editor.graphical} não foi incluído.";
              }
            ];

            home.sessionVariables = {
              EDITOR = terminal.command;
              VISUAL = terminal.command;
            };

            xdg.mimeApps = {
              enable = true;
              defaultApplications."text/plain" = graphical.desktopId;
            };
          };
      };
    };
  };
}
