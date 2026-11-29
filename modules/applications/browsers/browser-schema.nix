{ config, lib, ... }:
let
  browsers = config.default-apps.browser;

  # Aspecto incluído: liga programs.<program>, ou, sem essa opção, instala um pacote com esse nome.
  included =
    hmConfig: program:
    if hmConfig.programs ? ${program} then
      hmConfig.programs.${program}.enable
    else
      lib.any (p: lib.getName p == program) hmConfig.home.packages;
in
{
  options.default-apps.browser = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.submodule (
        { name, ... }:
        {
          options = {
            desktopId = lib.mkOption { type = lib.types.str; };
            privateFlag = lib.mkOption { type = lib.types.str; };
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
    description = "Navegadores que podem ser o principal.";
  };

  config.den = {
    schema.host.options.browser = lib.mkOption {
      type = lib.types.enum (lib.attrNames browsers);
      description = "Navegador padrão do sistema (deve ser incluído).";
    };

    aspects.default-browser = { host, ... }: {
      provides.to-users = {
        homeManager =
          {
            config,
            lib,
            pkgs,
            ...
          }:
          let
            browser = browsers.${host.browser};
            exe = lib.getExe config.programs.${browser.program}.finalPackage;
            # Mesmo --name do .desktop, para a barra de tarefas associar a janela ao ícone.
            launch = "${exe} --name ${lib.removeSuffix ".desktop" browser.desktopId}";
          in
          {
            assertions = [
              {
                assertion = included config browser.program;
                message = "browser = \"${host.browser}\", mas o aspecto ${host.browser} não foi incluído.";
              }
            ];

            xdg.mimeApps = {
              enable = true;
              defaultApplications = lib.genAttrs [
                "text/html"
                "application/xhtml+xml"
                "x-scheme-handler/http"
                "x-scheme-handler/https"
              ] (_: browser.desktopId);
            };

            home.packages = [
              (pkgs.writeShellScriptBin "default-browser" ''
                if [ "''${1-}" = --private ]; then
                  exec ${launch} ${browser.privateFlag}
                fi
                exec ${launch}
              '')
            ];
          };
      };
    };
  };
}
