{
  den.aspects.launch-binds = {
    homeManager = { lib, ... }: {
      options.launchBinds = lib.mkOption {
        type = lib.types.attrsOf (
          lib.types.submodule {
            options = {
              key = lib.mkOption {
                type = lib.types.str;
                description = "Combinação na sintaxe do niri (Mod+X); cada ambiente traduz para a sua.";
              };
              title = lib.mkOption { type = lib.types.str; };
              command = lib.mkOption {
                type = lib.types.str;
                description = "Comando de shell que o atalho executa.";
              };
            };
          }
        );
        default = { };
        description = "Atalhos que abrem apps; cada app declara o seu e todos os ambientes os aplicam.";
      };
    };
  };
}
