{
  den.aspects.essential = {
    nixos = {
      networking = {
        networkmanager.enable = true;
        nftables.enable = true;
      };

      # mDNS: acha os outros hosts como <host>.local; só servidor SSH se anuncia (ssh.nix).
      services.avahi = {
        enable = true;
        nssmdns4 = true;
      };
    };
  };
}
