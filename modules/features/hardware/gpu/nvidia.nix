{
  den.aspects.nvidia = {
    nixos = {
      services.xserver.videoDrivers = [ "nvidia" ];

      # Global de propósito: um app sem a variável volta o cache ao tamanho padrão.
      environment.sessionVariables.__GL_SHADER_DISK_CACHE_SIZE = "8589934592";

      hardware.nvidia = {
        # Módulo aberto é recomendado pela NVIDIA para RTX 20 pra frente
        open = true;
        # Preserva a VRAM ao suspender (serviços nvidia-suspend/resume).
        powerManagement.enable = true;
        # Fora de todo cache (compilaria localmente); configurações via nvidia-smi.
        nvidiaSettings = false;
      };
    };
  };
}
