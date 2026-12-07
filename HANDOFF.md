# HANDOFF

Last updated: 2026-12-07 20:49 UTC

## Estado atual

- Desktop com o pull de origin/main feito; mudanças locais sem commit, sem
  dry-run, build ou switch (plano de commits na conversa de 2026-12-07):
  - nh: `--optimise` em `cleanArgs`, `nix.optimise` removido; `nh-clean` com
    CPU/IO idle e `RandomizedDelaySec = 30min` (o timer atrasado disparava
    no boot junto com o optimise e travou a sessão).
  - `launchBinds` (`modules/desktop/launch-binds.nix`): cada app declara o
    atalho; niri, umbriel, KDE e xfce traduzem.
  - Apps padrão viraram batteries (`den.batteries.default-<categoria>`):
    terminal, editor e file-manager no `flp`, navegador em cada host.
  - `ly` só no aspire; dolphin fora dos stacks; `noctalia-session` como base
    do `niri-stack` e do `umbriel-stack`; `ladybird` no desktop.
  - Desktop: `kernel = "cachy"` mantido de propósito; `ssh.hostKey` ligado.
- Xfce: o HM não apaga o painel antigo do xfconf (com `tasklist`); trocar
  por docklike à mão ou resetar com `xfconf-query -c xfce4-panel -p / -R -r`.
  Atalhos: `commands/custom/override = true`; num perfil novo a seção custom
  fica sem os atalhos padrão do Xfce.
- `acer-wmi-battery` não funciona no aspire (E5-571: `unexpected length
  4`); o health mode fica só no nitro.
- Aspire com 3,7 GiB: o nixd do Zed usa ~1 GiB; o Xfce pareceu mais lento
  que o niri (testar `xfwm4 vblank_mode=xpresent`).

## Próximas ações

1. `nix flake check --no-build` passa (desktop e aspire avaliam, com o
   Stylix lendo `assets/themes/everforest.yaml`, sem IFD); falta o dry-run
   para ver o que compila; depois os commits.
2. Build host: no aspire, `cat ~/.ssh/id_ed25519.pub` (ou `ssh-keygen -t
   ed25519`), criar `modules/hosts/aspire/deploy.pub` e `ssh.deployKey` no
   aspire; push, switch no desktop, depois no aspire com
   `nh os switch . --build-host root@desktop.local`.
3. Switch e testes: ly, Xfce (dock, dois dedos, atalhos), niri; atalhos do
   `launchBinds` nos quatro ambientes.

## Blockers e pendentes (adiados)

- Niri: tirar `natural-scroll = false` (padrão); voltar `tap = true` se fizer
  falta; conferir o cursor do Stylix.
- GPU do desktop: VM faults da RX 570 apareceram com o 7.3.6-cachyos; se
  voltarem, testar LTS como specialisation.
- Nitro (inativo, `_default.nix` fora do import-tree): gerar `_hardware.nix`,
  confirmar bus IDs, `split_lock`, `predator_v4` e `health_mode`; ao
  reativar, dry-run logo, pois as batteries e o `launchBinds` não foram
  avaliados nele.
- Apagar canais antigos do root:
  `sudo rm -rf /root/.nix-defexpr/channels /nix/var/nix/profiles/per-user/root/channels*`.

Nenhum segredo foi adicionado aos arquivos rastreados (só chaves públicas SSH).
