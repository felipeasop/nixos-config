# Tema do Stylix: sem ele o Stylix fica desligado e quebram os aspectos que leem
# suas cores (niri, Umbriel, ZapZap, fish). Ligado, exige `base16Scheme` (paleta
# fixa) ou só `image` (paleta tirada do papel de parede; `polarity` força claro ou escuro).
# Vai para o sistema pelo `nixos` e para a home pelo `homeManager`.
let
  userName = "<usuário>";

  theme = { pkgs, ... }: {
    stylix = {
      enable = true;
      base16Scheme = "${pkgs.base16-schemes}/share/themes/<esquema>.yaml";
      polarity = "<dark | light | either>";

      cursor = {
        name = "<cursor>";
        package = pkgs."<pacote do cursor>";
        # size = <tamanho do cursor>;
      };

      fonts = {
        monospace = {
          name = "<fonte monoespaçada>";
          package = pkgs."<pacote da fonte>";
        };
        sansSerif = {
          name = "<fonte da interface>";
          package = pkgs."<pacote da fonte>";
        };
      };
    };
  };
in
{
  den.aspects.${userName} = {
    homeManager = theme;
    nixos = theme;
  };
}
