{ den, ... }: {
  den.aspects.noctalia-session = {
    includes = with den.aspects; [
      noctalia
      xdg-portals
    ];
  };
}
