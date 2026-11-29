# Modelo de schema de app: o host escolhe o principal entre os apps incluídos.
# Copie para modules/applications/<pasta>/<categoria>-schema.nix e troque <categoria>,
# os papéis e os campos. Inclua `default-<categoria>` em den.schema.host.includes
# (modules/defaults.nix) e declare a escolha nos hosts.
#
# Cada app se cadastra no próprio arquivo; `program` só quando difere do nome:
#   default-apps.<categoria>.terminal.<app> = { command = "<app>"; program = "<programs.nome>"; };
#
# Com um papel só (como browser e terminal), troque o attrset de papéis por um
# único `registry { ... }` e a opção do host por um único `lib.mkOption`.
{ config, lib, ... }:
let
  category = "<categoria>";
  apps = config.default-apps.${category};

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
  options.default-apps.${category} = {
    terminal = registry {
      command = lib.mkOption { type = lib.types.str; };
    };
    graphical = registry {
      desktopId = lib.mkOption { type = lib.types.str; };
    };
  };

  config.den = {
    schema.host.options.${category} = {
      terminal = lib.mkOption {
        type = lib.types.enum (lib.attrNames apps.terminal);
        description = "<o que a escolha de terminal controla>";
      };
      graphical = lib.mkOption {
        type = lib.types.enum (lib.attrNames apps.graphical);
        description = "<o que a escolha gráfica controla>";
      };
    };

    aspects."default-${category}" = { host, ... }: {
      provides.to-users = {
        homeManager =
          { config, ... }:
          let
            choice = host.${category};
            terminal = apps.terminal.${choice.terminal};
            graphical = apps.graphical.${choice.graphical};
          in
          {
            assertions = [
              {
                assertion = included config terminal.program;
                message = "${category}.terminal = \"${choice.terminal}\", mas o aspecto ${choice.terminal} não foi incluído.";
              }
              {
                assertion = included config graphical.program;
                message = "${category}.graphical = \"${choice.graphical}\", mas o aspecto ${choice.graphical} não foi incluído.";
              }
            ];

            # Efeitos da escolha: variáveis, xdg.mimeApps, scripts em home.packages.
            home.sessionVariables.EXEMPLO = terminal.command;
            xdg.mimeApps = {
              enable = true;
              defaultApplications."<mime/tipo>" = graphical.desktopId;
            };
          };
      };
    };
  };
}
