# gnome-keyring em todo host gráfico; o KWallet do Plasma vem do aspect kde.
{
  den.aspects.graphical = {
    nixos = {
      services.gnome.gnome-keyring.enable = true;
      security.pam.services.sddm.enableGnomeKeyring = true;
    };
  };
}
