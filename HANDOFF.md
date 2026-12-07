# HANDOFF

Last updated: 2026-12-07 20:30 UTC

## Estado atual

- 13 commits de 2026-12-07 só no aspire, sem push e sem dry-run, build ou
  switch (xfce, ly, Papirus, bateria do nitro, hook de mensagem e outros;
  ver `git log`). Um deploy feito do desktop antes do push os desfaz.
- Xfce: o HM não apaga o painel antigo do xfconf (com `tasklist`); trocar
  por docklike à mão ou resetar com `xfconf-query -c xfce4-panel -p / -R -r`.
- `acer-wmi-battery` não funciona no aspire (E5-571: `unexpected length
  4`); o health mode fica só no nitro.
- Aspire com 3,7 GiB: o nixd do Zed usa ~1 GiB; o Xfce pareceu mais lento
  que o niri (testar `xfwm4 vblank_mode=xpresent`).
- Desktop: VM faults da RX 570 só a partir do 7.3.6-cachyos; o commit usa
  `latest`. Itens do LinuxToys recusados: não reabrir sem fato novo.

## Próximas ações

1. Desktop como build host do aspire (`nh os switch . --build-host
   root@desktop.local`, rodado no aspire), pelo `modules/system/ssh.nix`:
   - no desktop: `sudo ssh-keygen -A`, passar o conteúdo de
     `/etc/ssh/ssh_host_ed25519_key.pub`;
   - criar `modules/hosts/desktop/ssh_host_ed25519_key.pub` com ele e
     `ssh.hostKey` no desktop; criar `modules/hosts/aspire/deploy.pub`
     (de `~/.ssh/id_ed25519.pub` do aspire) e `ssh.deployKey` no aspire;
   - commit `ssh: deixa o aspire usar o desktop como build host`, push,
     pull e switch no desktop, depois switch no aspire.
   A avaliação continua no aspire (1–2 GiB de RAM).
2. Push; `nix-direnv-reload`; dry-run de `aspire` e `desktop`, switch;
   testar ly, Xfce (dock, dois dedos) e niri.
3. Niri: voltar `tap = true` se o toque fizer falta, tirar
   `natural-scroll = false` (padrão) e conferir o cursor do Stylix.

## Blockers e pendentes

- GPU do desktop: se os VM faults seguirem no `latest` 7.3.6, testar LTS
  como specialisation.
- Nitro (inativo): gerar `_hardware.nix`, confirmar bus IDs,
  `split_lock`, `predator_v4` e `health_mode`.
- Apagar canais antigos do root:
  `sudo rm -rf /root/.nix-defexpr/channels /nix/var/nix/profiles/per-user/root/channels*`.

Nenhum segredo foi adicionado aos arquivos rastreados.
