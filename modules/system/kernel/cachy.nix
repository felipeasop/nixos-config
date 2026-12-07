{ inputs, ... }: {
  flake-file.inputs.chaotic = {
    url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
    # O home-manager do chaotic só serve às ferramentas de manutenção dele.
    inputs.home-manager.follows = "home-manager";
  };

  flake-duplicates.allowed."chaotic/nixpkgs" =
    "o cache nyx é gerado com o nixpkgs fixado pelo chaotic";

  # O módulo do chaotic adiciona o cache nyx (chaotic.nyx.cache.enable, ligado por padrão).
  den.aspects.cachy-kernel = {
    nixos = { pkgs, ... }: {
      imports = [ inputs.chaotic.nixosModules.default ];
      boot.kernelPackages = pkgs.linuxPackages_cachyos;
    };
  };
}
