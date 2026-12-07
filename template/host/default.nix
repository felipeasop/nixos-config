# Copie para modules/hosts/<host>/default.nix depois de gerar o _hardware.nix (README, "Novo host").
{ den, ... }:
let
  system = "<sistema, ex.: x86_64-linux>";
  hostName = "<host>";
  userName = "<usuário>";
in
{
  den = {
    hosts.${system}.${hostName} = {
      stateVersion = "<versão do NixOS instalada; nunca mudar depois>";
      bootloader = "<systemd-boot | grub>";
      kernel = "<latest | cachy>";
      gpus = [ "<amd | intel | nvidia>" ];
      users.${userName} = { };
    };

    aspects.${hostName} = {
      includes = with den.aspects; [
        (den.batteries.default-browser "<navegador>")

        # <aspectos do host: outros navegadores, DEs / WMs, perfil (laptop), ...>

        { nixos = import ./_hardware.nix; }
      ];
    };
  };
}
