# Como no CachyOS: um serviço travado segura o desligamento por 10 s, não pelos 90 s do systemd.
{
  den.aspects.essential = {
    nixos = {
      systemd = {
        settings.Manager.DefaultTimeoutStopSec = "10s";
        user.settings.Manager.DefaultTimeoutStopSec = "10s";
      };
    };
  };
}
