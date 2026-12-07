{
  den.aspects.niri = {
    homeManager = { config, ... }: {
      stylix.targets.niri.enable = true;

      programs.niri.settings.layout =
        let
          c = config.lib.stylix.colors.withHashtag;
        in
        {
          gaps = 6;

          background-color = "transparent";

          default-column-width.proportion = 0.5;

          border = {
            width = 1.5;
            active.color = c.base0B;
          };

          shadow.color = "${c.base02}70";

          tab-indicator = {
            active.color = c.base0B;
            inactive.color = "${c.base0B}60";
            urgent.color = c.base08;
          };

          insert-hint.display.color = "${c.base0B}80";
        };
    };
  };
}
