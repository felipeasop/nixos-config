# Copie para modules/hosts/<host>/default.nix depois de gerar o _hardware.nix (README, "Novo host").
# Os apps escolhidos (browser, terminal, editor, file-manager) precisam estar incluídos,
# aqui ou no usuário; senão o build dá erro.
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
      browser = "<navegador>";
      terminal = "<terminal>";
      editor = {
        terminal = "<editor de terminal>";
        graphical = "<editor gráfico>";
      };
      file-manager = {
        terminal = "<gerenciador de arquivos de terminal>";
        graphical = "<gerenciador de arquivos gráfico>";
      };
      gpus = [ "<amd | intel | nvidia>" ];
      users.${userName} = { };
    };

    aspects.${hostName} = {
      includes = with den.aspects; [
        # <aspectos do host: navegador escolhido, DEs / WMs, perfil (laptop), ...>

        { nixos = import ./_hardware.nix; }
      ];
    };
  };
}
