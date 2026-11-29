# Home standalone para Nix fora do NixOS, aplicada com `nh home switch`; usa o aspecto
# do usuário. Em host NixOS não precisa: a home segue a versão do host. Apague se não usar.
let
  system = "<sistema, ex.: x86_64-linux>";
  userName = "<usuário>";
in
{
  den.homes.${system}.${userName}.stateVersion =
    "<versão do Home Manager na instalação; nunca mudar depois>";
}
