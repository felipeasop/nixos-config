{ den, ... }:
let
  components = with den.aspects; [
    # Emuladores
    azahar
    eden
    melonds

    # Compatibilidade e modding
    protonup-qt
    r2modman

    # Desempenho e monitoramento
    mangohud
    gamemode

    # Plataformas e launchers
    steam
    sober # Roblox
    prismlauncher # Minecraft
  ];
in
{
  den.aspects.gaming-stack = {
    includes = components;

    # Cache de shaders da Mesa com 10 GB em vez de 1 GB: menos recompilação (stutter) entre sessões.
    nixos = {
      environment.sessionVariables.MESA_SHADER_CACHE_MAX_SIZE = "10G";
    };
  };
}
