# HANDOFF

Last updated: 2026-11-29 02:08 UTC

## Estado atual

- Working tree todo commitado em 34 commits (7d7194c..HEAD), um objetivo
  por commit. Validação: dry-run de `desktop`, `aspire` e `flp` antes dos
  commits; nada ativado (`nh os switch` não rodou).
- O sistema em uso ainda é a geração 127: Mesa 26.2.6 fixado, sem os
  commits desta série. A config voltou ao Mesa do nixpkgs (26.3.1): a
  fixação não impediu as falhas da GPU e foi tirada do histórico.
- GPU do desktop (RX 570, amdgpu gfx8): falhas de VM e travamentos desde
  2026-11-25 (KWin, plasmashell, Zen, Zed), com Mesa 26.3.1 e 26.2.6.
  Começaram 3 dias após o kernel CachyOS 7.3.5; sem erros de AER/MCE,
  link PCIe x16 8 GT/s, 51 °C. Em 2026-11-28 22:18 um travamento derrubou
  a máquina duas vezes. O usuário decidiu não mexer no kernel e observar
  se há um padrão.
- A queda esvaziou 47 arquivos do working tree durante o stash do prek;
  foram restaurados do backup e o `git fsck` passa.
- Hooks: prek reinstalado com `--force` (os `.legacy` do pre-commit em
  Python apontavam para um binário apagado).
- `nix flake check --no-build` falha por IFD do Stylix; o AGENTS.md usa o
  dry-run dos hosts como checagem.
- Decisões do usuário: aspire sem gerenciador de login e com `# lxqt`;
  `nix-ld.nix` fica; Vencord no Discord; um papel de parede de
  `assets/wallpaper/` sorteado por boot (`features/graphical/wallpaper.nix`) e o
  avatar `~/.face` valem para KDE, niri e Umbriel; o SDDM fica fora.

## Próximas ações

1. `nh os switch` no desktop e no aspire (depois de dry-run) e reboot
   para o zswap desligado valer.
2. Após o switch: apagar canais antigos
   (`/nix/var/nix/profiles/per-user/root/channels*`, `~/.nix-defexpr`),
   testar rede do Podman com nftables, `aspire.local`, o keyring no niri
   (`busctl --user status org.freedesktop.secrets`), `launch-yazi`
   duplicado no KDE e o papel de parede: apagar `[wallpaper.default]`,
   `[wallpaper.last]` e `[wallpaper.monitors.*]` de
   `~/.local/state/noctalia/settings.toml`, que vencem o sorteio.
3. Se as falhas da GPU voltarem: anotar app e horário
   (`journalctl -k | grep -E 'GPU fault|ring .* timeout'`) e decidir entre
   testar o kernel `latest` e um teste de VRAM (`memtest_vulkan`).

## Blockers e pendentes

- Branches locais `backup/pre-commits-2026-11-29` e
  `backup/pre-remove-mesa-2026-11-29` (e outros `backup/*` antigos)
  aguardam confirmação para serem apagados.
- Nitro: gerar `_hardware.nix`, confirmar bus IDs; EGL i686 da NVIDIA fora
  dos caches com `enable32Bit`.
- KWin/SDDM no amdgpu (RGBA8888, KDE bugs 528374/528701): contorno não
  testado `KWIN_FORCE_SW_CURSOR=1`.
- LUKS (na próxima reinstalação dos notebooks) e lanzaboote ficam para
  depois.

Nenhum segredo foi adicionado aos arquivos rastreados.
