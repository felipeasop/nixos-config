{ config, lib, ... }:
let
  fileManagers = config.default-apps.file-manager;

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
              command = lib.mkOption { type = lib.types.str; };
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
  options.default-apps.file-manager = {
    terminal = registry { };
    graphical = registry {
      desktopId = lib.mkOption { type = lib.types.str; };
    };
  };

  config.den = {
    schema.host.options.file-manager = {
      terminal = lib.mkOption {
        type = lib.types.enum (lib.attrNames fileManagers.terminal);
        description = "Gerenciador de arquivos de terminal entre os incluídos: Mod+E.";
      };
      graphical = lib.mkOption {
        type = lib.types.enum (lib.attrNames fileManagers.graphical);
        description = "Gerenciador de arquivos gráfico entre os incluídos: abre pastas e Mod+Shift+E.";
      };
    };

    aspects.default-file-manager = { host, ... }: {
      provides.to-users = {
        homeManager =
          { config, pkgs, ... }:
          let
            terminal = fileManagers.terminal.${host.file-manager.terminal};
            graphical = fileManagers.graphical.${host.file-manager.graphical};
          in
          {
            assertions = [
              {
                assertion = included config terminal.program;
                message = "file-manager.terminal = \"${host.file-manager.terminal}\", mas o aspecto ${host.file-manager.terminal} não foi incluído.";
              }
              {
                assertion = included config graphical.program;
                message = "file-manager.graphical = \"${host.file-manager.graphical}\", mas o aspecto ${host.file-manager.graphical} não foi incluído.";
              }
            ];

            xdg.mimeApps = {
              enable = true;
              defaultApplications."inode/directory" = graphical.desktopId;
            };

            home.packages = [
              (pkgs.writeShellScriptBin "default-file-manager" ''
                if [ "''${1-}" = --terminal ]; then
                  exec ${terminal.command}
                fi
                exec ${graphical.command} "$@"
              '')
            ];
          };
      };
    };
  };
}
