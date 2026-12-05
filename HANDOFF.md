# HANDOFF

Last updated: 2026-12-05 02:06 UTC

## Estado atual

- Sessão de 2026-12-04/05: `nh os switch` no desktop e no aspire funcionou
  (gerações com o dix). Depois disso entraram dois commits, ainda não
  validados (sem dry-run, build ou switch):
  - `stylix`: `enableReleaseChecks = false` no bloco comum (cobre NixOS,
    HM em hosts e homes standalone). O master do Stylix ainda declara
    26.11 e o nixpkgs unstable é 27.05; tirar a linha quando o Stylix
    subir a release (`nix flake update stylix`).
  - `graphical`: saiu `services.xserver` (Xorg ligado em todo host sem
    sessão X11; KDE usa SDDM em Wayland, aspire usa niri). O Xwayland
    segue para apps X. O aspect de LXQt/Xfce que vier liga o Xorg nele
    mesmo: `services.xserver = { enable = true; excludePackages =
    [ pkgs.xterm ]; }`, pois os módulos do nixpkgs não ligam sozinhos.
- Fora de commit, só nesta máquina: `modules/hosts/desktop/default.nix`
  com `kernel = "cachy"` (o commit tem `latest`). O switch atual do
  desktop já usa o cachy. Decidir se fica: o `latest` servia para isolar
  os VM faults da RX 570 (abaixo).
- Avisos restantes do switch, inofensivos: colisão do `su.1.gz` (shadow
  e sudo-rs; o `su` em uso é o do sudo-rs), `gawknotes.info` sem entrada.
- Itens do LinuxToys avaliados e recusados (preempt=full, swappiness 60,
  dirty_bytes, buffers TCP 128 MB, earlyoom, preload, ufw, ananicy,
  min_free_kbytes, GSK_RENDERER, umip): não reabrir sem fato novo.
- Em observação: dmemcg-booster (RX 570 com 4 GB), `PROTON_ENABLE_WAYLAND`
  por jogo, `tcp_slow_start_after_idle=0`.
- GPU do desktop (RX 570): VM faults (`GPU fault detected`) só a partir
  do 7.3.6-cachyos; 26 boots em 7.2.2–7.3.5 sem nenhum. Afetados
  kwin_wayland, zen, steamwebhelper. Overdrive descartado. Separado:
  kwin 6.8.3 SIGSEGV em `syncTabletWithMouse` no login.
- Guix avaliado em 2026-12-03/04: ficar no NixOS.

## Próximas ações

1. Dry-run de `desktop` e `aspire` com os commits de stylix e graphical,
   depois switch; testar login no SDDM (desktop) e no niri (aspire) e um
   app X11 via Xwayland.
2. Criar o aspect `lxqt` ou `xfce` em `modules/desktop/environments/`
   com o Xorg nele (o `# lxqt` no aspire ainda aponta para nada).
3. GPU: resolver `kernel` cachy vs latest; se os VM faults seguirem no
   `latest` 7.3.6, testar LTS como specialisation e o changelog
   7.3.5→7.3.6 em `drm/amdgpu` gmc_v8/TLB.

## Blockers e pendentes

- Nitro (inativo, `_default.nix`): gerar `_hardware.nix`, confirmar bus
  IDs, `dmesg | grep split_lock` e os perfis do `acer_wmi predator_v4`.
- Apagar canais antigos do root (avisam a cada switch):
  `sudo rm -rf /root/.nix-defexpr/channels /nix/var/nix/profiles/per-user/root/channels*`.
- Pendências anteriores: testar Podman com nftables, keyring no niri,
  `KWIN_FORCE_SW_CURSOR=1`, LUKS e lanzaboote; `intel-graphics` sem o
  porquê da saída do `libvdpau-va-gl` (commit `b6de38f`).

Nenhum segredo foi adicionado aos arquivos rastreados.
