{ den, ... }: {
  den.aspects.graphical = {
    includes = [ den.aspects.stylix ];

    nixos = {
      services.speechd.enable = false;
    };
  };
}
