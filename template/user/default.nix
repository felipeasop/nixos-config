# Copie esta pasta para modules/users/<usuário>/ e troque os marcadores.
{ den, ... }:
let
  userName = "<usuário>";
  identity = {
    name = "<nome>";
    email = "<email>";
  };
in
{
  den.aspects.${userName} = {
    includes = with den.aspects; [
      den.batteries.primary-user # admin (wheel); tire se o usuário não for
      (den.batteries.user-shell "<shell>")
      (den.batteries.default-terminal "<terminal>")
      (den.batteries.default-editor {
        terminal = "<editor de terminal>";
        graphical = "<editor gráfico>";
      })
      (den.batteries.default-file-manager {
        terminal = "<gerenciador de arquivos de terminal>";
        graphical = "<gerenciador de arquivos gráfico>";
      })

      # <outros aspectos do usuário>
    ];

    homeManager = {
      wallpaper.directory = "<pasta de papéis de parede, ex.: ./wallpapers>";

      programs.git = {
        enable = true;
        settings.user = identity;
      };
    };
  };
}
