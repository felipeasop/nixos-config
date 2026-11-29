{ config, lib, ... }:
let
  terminals = config.default-apps.terminal;

  # Aspecto incluído: liga programs.<program>, ou, sem essa opção, instala um pacote com esse nome.
  included =
    hmConfig: program:
    if hmConfig.programs ? ${program} then
      hmConfig.programs.${program}.enable
    else
      lib.any (p: lib.getName p == program) hmConfig.home.packages;
in
{
  options.default-apps.terminal = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.submodule (
        { name, ... }:
        {
          options = {
            desktopId = lib.mkOption { type = lib.types.str; };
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
    description = "Terminais que podem ser o principal; cada um se cadastra no próprio arquivo.";
  };

  config.den = {
    schema.host.options.terminal = lib.mkOption {
      type = lib.types.enum (lib.attrNames terminals);
      description = "Terminal principal entre os incluídos: o que o xdg-terminal-exec abre.";
    };

    aspects.default-terminal = { host, ... }: {
      provides.to-users = {
        homeManager =
          { config, ... }:
          let
            terminal = terminals.${host.terminal};
          in
          {
            assertions = [
              {
                assertion = included config terminal.program;
                message = "terminal = \"${host.terminal}\", mas o aspecto ${host.terminal} não foi incluído.";
              }
            ];

            xdg.terminal-exec = {
              enable = true;
              settings.default = [ terminal.desktopId ];
            };
          };
      };
    };
  };
}
