{
  config,
  den,
  lib,
  ...
}:
let
  browsers = config.default-apps.browser;
in
{
  options.default-apps.browser = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.submodule {
        options = {
          desktopId = lib.mkOption { type = lib.types.str; };
          privateFlag = lib.mkOption { type = lib.types.str; };
        };
      }
    );
    default = { };
    description = "Navegadores que podem ser o principal; cada um se cadastra no próprio arquivo.";
  };

  # Inclui o navegador e o torna o que abre links e o default-browser.
  config.den.batteries.default-browser =
    name:
    let
      browser = browsers.${name} or (throw "default-browser: ${name} não está em default-apps.browser");
    in
    {
      name = "default-browser(${name})";
      includes = [ den.aspects.${name} ];
      homeManager =
        { config, pkgs, ... }:
        let
          exe = lib.getExe config.programs.${name}.finalPackage;
          # Mesmo --name do .desktop, para a barra de tarefas associar a janela ao ícone.
          launch = "${exe} --name ${lib.removeSuffix ".desktop" browser.desktopId}";
        in
        {
          xdg.mimeApps = {
            enable = true;
            defaultApplications = lib.genAttrs [
              "text/html"
              "application/xhtml+xml"
              "x-scheme-handler/http"
              "x-scheme-handler/https"
            ] (_: browser.desktopId);
          };

          launchBinds = {
            browser = {
              key = "Mod+B";
              title = "Open Browser";
              command = "default-browser";
            };
            browser-private = {
              key = "Mod+Shift+B";
              title = "Open Browser (Private)";
              command = "default-browser --private";
            };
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
}
