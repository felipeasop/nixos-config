{
  den.aspects.essential = {
    nixos = {
      networking = {
        networkmanager.enable = true;
        nftables.enable = true;
      };

      # mDNS: acha os outros hosts como <host>.local; só servidor SSH se anuncia (ssh.nix).
      services = {
        avahi = {
          enable = true;
          nssmdns4 = true;
        };

        # Cache de DNS local; o NetworkManager passa a usá-lo. O mDNS fica com o Avahi.
        resolved = {
          enable = true;
          settings.Resolve.MulticastDNS = false;
        };
      };
    };
  };
}
