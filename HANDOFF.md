# HANDOFF

Last updated: 2026-12-04 23:48 UTC

## Estado atual

- Working tree limpo: as mudanças pendentes entraram em 15 commits por
  objetivo (`b1031ed`..`9b48473`): lock e CLI nova do noctalia, noctalia,
  system-monitor, fastfetch, claude-code (hook de curl/wget), thunderbird,
  `hardware.graphics` no schema de GPU, LACT na RX 570, ajustes do
  CachyOS, `scx` como aspect próprio, EPP no auto-cpufreq, kernel
  `latest` no desktop, systemd-resolved e cleanup do nh.
- Nada validado: sem dry-run, build ou switch desde essas mudanças.
- Itens do LinuxToys avaliados e recusados (preempt=full, swappiness 60,
  dirty_bytes, buffers TCP 128 MB, earlyoom, preload, ufw, ananicy,
  min_free_kbytes, GSK_RENDERER, umip): não reabrir sem fato novo.
- Em observação: dmemcg-booster (RX 570 com 4 GB), `PROTON_ENABLE_WAYLAND`
  por jogo, `tcp_slow_start_after_idle=0`.
- GPU do desktop (RX 570), pelo journal de 73 boots desde 2026-08-31:
  - VM faults (`GPU fault detected`) só a partir do 7.3.6-cachyos; 26
    boots em 7.2.2–7.3.5 sem nenhum, com o mesmo nixpkgs `2786a2a` e o
    mesmo kwin. Firmware trocou em 2026-11-28 e as falhas seguiram.
    Overdrive/undervolt descartado (ligado só depois das falhas).
  - Afetados: kwin_wayland, zen, steamwebhelper (pior caso 2026-11-30
    17:51: gfx timeout, reset BACO, Xwayland morreu).
  - O desktop agora usa o kernel `latest` do nixpkgs, também 7.3.6: se as
    falhas seguirem nele, a regressão é do kernel, não dos patches Cachy.
  - Separado da GPU: kwin 6.8.3 SIGSEGV em `syncTabletWithMouse` no login;
    suspensão de 2026-11-30 20:45 não voltou.
- Avaliação de migração para Guix (sessão de 2026-12-03/04): conclusão
  foi ficar no NixOS; se quiser testar, o caminho é `services.guix` mais
  `guix system vm` numa config Guix em repositório separado.

## Próximas ações

1. Dry-run de `desktop` e `aspire`, depois `nh os switch` e reboot.
   Conferir `resolvectl status`, `ping <host>.local`,
   `cat /sys/block/sd*/queue/scheduler` e `systemctl status lactd`.
2. GPU: acompanhar VM faults no `latest` 7.3.6; se aparecerem, testar
   kernel LTS como opção de boot extra (specialisation) e procurar no
   changelog 7.3.5→7.3.6 commits em `drm/amdgpu` gmc_v8/TLB.
   `memtest_vulkan` só se falhar fora do 7.3.6.
3. `intel-graphics`: registrar o motivo de ter saído o `libvdpau-va-gl` e
   o VA-API forçado no Firefox (commit `b6de38f` não traz o porquê).

## Blockers e pendentes

- Nitro (inativo, `_default.nix`): gerar `_hardware.nix`, confirmar bus
  IDs, `dmesg | grep split_lock` e os perfis do `acer_wmi predator_v4`.
- Pendências anteriores: apagar canais antigos, testar Podman com
  nftables, keyring no niri, `KWIN_FORCE_SW_CURSOR=1`, LUKS e lanzaboote.

Nenhum segredo foi adicionado aos arquivos rastreados.
