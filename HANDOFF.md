# HANDOFF

Last updated: 2026-12-07 19:57 UTC

## Estado atual

- Sessão de 2026-12-07 (no aspire): 12 commits, nenhum validado (sem
  dry-run, build ou switch). Os principais:
  - `xfce` novo, incluído no aspire ao lado do niri: Xorg sem xterm,
    `clickfinger` no touchpad (o X11 não lê o do niri), whiskermenu e
    docklike. O painel não é declarado: arrumar pela interface. O HM não
    apaga o painel antigo do xfconf (com `tasklist`); trocar por docklike
    à mão ou resetar com `xfconf-query -c xfce4-panel -p / -R -r`.
  - `ly` substitui o SDDM para o flp; o `kde` liga o SDDM com `mkDefault`.
  - Papirus pelo Stylix (`theme.nix`), `wallpaper.directory` obrigatório,
    cache nyx a cargo do módulo do chaotic, `fastfetch` num arquivo só.
  - `hosts/nitro`: health mode da Acer (carga em 80%). Testado no aspire
    (E5-571): o `acer-wmi-battery` recusa o firmware (`unexpected length
    4`), então não há aspect compartilhado.
  - `niri`: saiu `tap = true` (toque para clicar) e o cursor do Stylix;
    focus ring virou borda; `natural-scroll = false` é o padrão e deveria
    sair. Conferir no uso.
  - `commit-msg-style` refeito com corpo obrigatório e exceção para
    merge/revert/fixup/squash; vale após `nix-direnv-reload`.
- Memória do aspire (3,7 GiB): o nixd do Zed usa ~1 GiB em três
  avaliações (nixpkgs, opções NixOS e HM); o Xfce pareceu mais lento que
  o niri. Testar `xfwm4 vblank_mode=xpresent` ou compositor desligado.
- Desktop: o kernel `latest` está commitado; os VM faults da RX 570
  apareceram só a partir do 7.3.6-cachyos (26 boots em 7.2.2–7.3.5 sem
  nenhum). Itens do LinuxToys recusados: não reabrir sem fato novo.

## Próximas ações

1. `nix-direnv-reload`, dry-run de `aspire` e `desktop`, depois switch;
   testar login no ly, Xfce (dock, dois dedos) e niri (toque, cursor).
2. Revisar o commit do niri: voltar `tap = true` se o toque fizer falta,
   tirar `natural-scroll = false` e conferir o cursor.
3. GPU do desktop: se os VM faults seguirem no `latest` 7.3.6, testar LTS
   como specialisation e o changelog 7.3.5→7.3.6 em `drm/amdgpu`.

## Blockers e pendentes

- Nitro (inativo, `_default.nix`): gerar `_hardware.nix`, confirmar bus
  IDs, `split_lock`, `predator_v4` e o `health_mode` da bateria.
- Apagar canais antigos do root (avisam a cada switch):
  `sudo rm -rf /root/.nix-defexpr/channels /nix/var/nix/profiles/per-user/root/channels*`.
- Pendências anteriores: Podman com nftables, keyring no niri,
  `KWIN_FORCE_SW_CURSOR=1`, LUKS e lanzaboote; `intel-graphics` sem o
  porquê da saída do `libvdpau-va-gl` (commit `b6de38f`).

Nenhum segredo foi adicionado aos arquivos rastreados.
