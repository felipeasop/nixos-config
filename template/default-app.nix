# Modelo de app padrão: uma battery que inclui o app escolhido e o torna o principal.
# Copie para modules/applications/<pasta>/default-<categoria>.nix e troque <categoria>,
# os campos e os efeitos. Quem inclui a battery é dono da escolha:
#   (den.batteries.default-<categoria> "<app>")   # no usuário ou no host
#
# Cada app se cadastra no próprio arquivo, e o nome é o do seu aspecto:
#   default-apps.<categoria>.<app> = { desktopId = "<app>.desktop"; };
#
# Com dois papéis (como editor e file-manager), use um registro por papel e receba
# { terminal, graphical } na battery; ver modules/applications/development/editors/default-editor.nix.
{
  config,
  den,
  lib,
  ...
}:
let
  category = "<categoria>";
  apps = config.default-apps.${category};
in
{
  options.default-apps.${category} = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.submodule {
        options.desktopId = lib.mkOption { type = lib.types.str; };
      }
    );
    default = { };
  };

  config.den.batteries."default-${category}" =
    name:
    let
      app = apps.${name} or (throw "default-${category}: ${name} não está em default-apps.${category}");
    in
    {
      name = "default-${category}(${name})";
      includes = [ den.aspects.${name} ];
      homeManager = {
        # Efeitos da escolha: xdg.mimeApps, variáveis, scripts em home.packages, launchBinds.
        xdg.mimeApps = {
          enable = true;
          defaultApplications."<mime/tipo>" = app.desktopId;
        };
      };
    };
}
