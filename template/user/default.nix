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

      # <aspectos do usuário: apps escolhidos no host (terminal, editor, ...) e os demais>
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
