{
  den.aspects.essential = {
    nixos = {
      stylix.targets.console.enable = true;

      console.keyMap = "br-abnt2";
      services.xserver.xkb.layout = "br";

      time.timeZone = "America/Sao_Paulo";

      i18n.defaultLocale = "pt_BR.UTF-8";
    };
  };
}
