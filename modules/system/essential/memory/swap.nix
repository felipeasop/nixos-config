# Swap comprimido na RAM. Sem swap em disco por trás, o tamanho é só o teto:
# a RAM é ocupada conforme o uso.
{
  den.aspects.essential = {
    nixos = {
      # O zswap ficaria na frente do zram e comprimiria as páginas duas vezes.
      boot.kernelParams = [ "zswap.enabled=0" ];

      zramSwap = {
        enable = true;
        memoryPercent = 100;
        priority = 100;
        algorithm = "zstd";
      };
    };
  };
}
