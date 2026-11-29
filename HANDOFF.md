# HANDOFF

Last updated: 2026-11-29 00:20 UTC

## Estado atual

Tudo abaixo está no working tree, **sem commit e sem validação** (sem flake
check nem dry-run; só nixfmt/deadnix nos arquivos alterados). `nh os switch`
falhou por `stylix` indefinido: arquivos novos estavam fora do git
(`git add -N` já feito em `editors/nvim/`, `features/hardware/` e
`features/graphical/stylix.nix`; não testado).

- Swap: só zram de 100%, zswap desligado; desktop sem swap no SSD; aspire
  mantém o `/swapfile`. Mesa 26.2.6 fixado no desktop (`nixpkgs-mesa`).
- `essential/` em pastas; `security` distribuído (`sudo-rs` no essential,
  keyring no `graphical`); `ssh` em `system/`; `features/hardware/` e
  `features/graphical/`. `controllers`, gamescope, tmux, arduino, LXQt e
  Cosmic removidos.
- Sistema: canais desligados, nftables, `/tmp` limpo no boot, nix-daemon
  idle, sem fail2ban, mDNS anunciado só por servidor SSH. Deploy segue como
  root. Keyring testado: o PAM do login (substack do SDDM) sobe o daemon;
  a parte do Home Manager não fazia falta.
- Schemas de app (`browser`, `terminal`, `editor`, `file-manager`) com
  cadastro `default-apps.<categoria>` em cada app; `stateVersion` por
  host/home; `template/` só com marcadores.
- AGENTS reestruturado com base na doc do Claude Code, no guia de prompting
  da Anthropic e no post do GitHub sobre AGENTS.md: *Boundaries*
  (Always/Ask first/Never), *Commands*, seção de code smells (novas:
  duplicate code, hardcoded data, large module), regra de commits
  esclarecida; um bullet por linha (118 linhas).
- Decisões do usuário: aspire fica sem gerenciador de login e com `# lxqt`;
  `nix-ld.nix` fica (conflita com a regra nova do padrão do upstream);
  Vencord, `fastfetch/config.json` e Firefox no desktop ficam como estão;
  papéis de parede `daisy*.jpg` fora dos commits.

## Próximas ações

1. Rodar `nix flake check` e dry-run dos três hosts; refazer o plano de
   commits (14 montados na sessão, agora dividindo `defaults.nix`, hosts e
   flake por objetivo) e aprovar; reescrever este arquivo no último commit.
2. Após o switch: reboot (zswap), apagar canais antigos
   (`/nix/var/nix/profiles/per-user/root/channels*`, `~/.nix-defexpr`),
   testar rede do Podman com nftables, `aspire.local` e o keyring no niri
   (`busctl --user status org.freedesktop.secrets`), conferir `launch-yazi`
   duplicado no KDE, apagar `backup/pre-nix-fixes-2026-11-23`.

## Blockers e pendentes

- Nitro: gerar `_hardware.nix`, confirmar bus IDs; EGL i686 da NVIDIA fora
  dos caches com `enable32Bit`.
- KWin/SDDM no amdgpu (RGBA8888, KDE bugs 528374/528701): contorno não
  testado `KWIN_FORCE_SW_CURSOR=1`.
- LUKS (na próxima reinstalação dos notebooks) e lanzaboote ficam para depois.

Nenhum segredo foi adicionado aos arquivos rastreados.
