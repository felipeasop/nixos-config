{
  den.aspects.ly = {
    nixos = {
      services.displayManager = {
        ly.enable = true;
        # Substitui o display manager padrão do ambiente (o SDDM do kde).
        sddm.enable = false;
      };
    };
  };
}
