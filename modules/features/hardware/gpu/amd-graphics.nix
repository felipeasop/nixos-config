{
  den.aspects.amd-graphics = {
    nixos = {
      environment.sessionVariables = {
        MESA_SHADER_CACHE_MAX_SIZE = "8G";
      };
    };
  };
}
