{
  config,
  den,
  lib,
  ...
}:
let
  fileManagers = config.default-apps.file-manager;

  registry =
    options:
    lib.mkOption {
      type = lib.types.attrsOf (lib.types.submodule { inherit options; });
      default = { };
    };
in
{
  options.default-apps.file-manager = {
    terminal = registry {
      command = lib.mkOption { type = lib.types.str; };
    };
    graphical = registry {
      command = lib.mkOption { type = lib.types.str; };
      desktopId = lib.mkOption { type = lib.types.str; };
    };
  };

  # Inclui os dois gerenciadores: o gráfico abre pastas, e o default-file-manager abre um ou outro.
  config.den.batteries.default-file-manager =
    { terminal, graphical }:
    let
      lookup =
        role: name:
        fileManagers.${role}.${name}
          or (throw "default-file-manager: ${name} não está em default-apps.file-manager.${role}");
    in
    {
      name = "default-file-manager(${terminal},${graphical})";
      includes = [
        den.aspects.${terminal}
        den.aspects.${graphical}
      ];
      homeManager = { pkgs, ... }: {
        xdg.mimeApps = {
          enable = true;
          defaultApplications."inode/directory" = (lookup "graphical" graphical).desktopId;
        };

        launchBinds = {
          file-manager-terminal = {
            key = "Mod+E";
            title = "File Manager (Terminal)";
            command = "default-file-manager --terminal";
          };
          file-manager = {
            key = "Mod+Shift+E";
            title = "File Manager";
            command = "default-file-manager";
          };
        };

        home.packages = [
          (pkgs.writeShellScriptBin "default-file-manager" ''
            if [ "''${1-}" = --terminal ]; then
              exec ${(lookup "terminal" terminal).command}
            fi
            exec ${(lookup "graphical" graphical).command} "$@"
          '')
        ];
      };
    };
}
