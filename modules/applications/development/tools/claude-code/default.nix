let
  # Programas do `ask` também pedem confirmação quando chamados via nixpkgs#.
  askedPackages = [
    "sudo*"
    "nixos-rebuild*"
    "nixos-install-tools"
    "nh"
    "home-manager"
    "nix"
    "nodejs*"
    "uv"
    "pipx"
    "go"
    "go_*"
    "curl*"
    "wget*"
    "xh"
  ];
  askedViaNixpkgs = builtins.concatMap (pkg: [
    "Bash(nix run nixpkgs#${pkg} *)"
    "Bash(nix shell nixpkgs#${pkg} *)"
  ]) askedPackages;
in
{
  den.aspects.claude-code = {
    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        curlGuard = pkgs.writeShellApplication {
          name = "claude-curl-guard";
          runtimeInputs = with pkgs; [
            coreutils
            jq
            shfmt
          ];
          text = ''
            ask() {
              jq -nc --arg r "$1" '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "ask", permissionDecisionReason: $r}}'
              exit 0
            }
            input=$(cat)
            cmd=$(jq -r '.tool_input.command // ""' <<<"$input")
            case $cmd in *curl* | *wget*) ;; *) exit 0 ;; esac
            cwd=$(jq -r '.cwd // ""' <<<"$input")
            ast=$(shfmt --to-json <<<"$cmd" 2>/dev/null) || ask "curl/wget: o shfmt não entendeu o comando"
            jq -c --arg cwd "$cwd" --arg scratch "/tmp/claude-$(id -u)" -f ${./curl-guard.jq} <<<"$ast" \
              || ask "curl/wget: falha ao analisar o comando"
          '';
        };
      in
      {
        home.packages = [ pkgs.wl-clipboard ];

        programs.claude-code = {
          enable = true;
          configDir = "${config.xdg.configHome}/claude";
          mutableSettings = true;
          settings = {
            attribution = {
              commit = "";
              pr = "";
            };
            # curl/wget passam sem pergunta só quando leem (tela ou /tmp/claude-<uid>).
            hooks.PreToolUse = [
              {
                matcher = "Bash";
                hooks = [
                  {
                    type = "command";
                    command = lib.getExe curlGuard;
                    timeout = 10;
                  }
                ];
              }
            ];
            permissions = {
              allow = [
                "Bash(nix eval *)"
                "Bash(nix flake check --no-build *)"
                "Bash(nix flake show *)"
                "Bash(nix flake metadata *)"
                "Bash(nix build --dry-run *)"
                "Bash(nix path-info *)"
                "Bash(nix derivation show *)"
                "Bash(nix why-depends *)"
                "Bash(nix log *)"
                "Bash(nix search *)"
                "Bash(nix-instantiate --eval *)"
                "Bash(nix-store --query *)"
                "Bash(nix-diff *)"
                "Bash(nix fmt *)"
                "Bash(nix run nixpkgs#*)"
                "Bash(nix shell nixpkgs#*)"
                "Bash(nix run .#*)"
                "Bash(jq *)"
                "Bash(systemctl status *)"
                "Bash(journalctl *)"
                "Bash(lspci *)"
              ];
              ask = [
                "Bash(sudo *)"
                "Bash(nix flake update *)"
                "Bash(nixos-rebuild *)"
                "Bash(nixos-generate-config *)"
                "Bash(nh os *)"
                "Bash(nh home *)"
                "Bash(home-manager *)"
                "Bash(nix-collect-garbage *)"
                "Bash(nix store gc *)"
                "Bash(nix store delete *)"
                "Bash(nix-store --gc *)"
                "Bash(nix-store --delete *)"
                "Bash(nix run github:*)"
                "Bash(nix run gitlab:*)"
                "Bash(nix run git+*)"
                "Bash(nix run http*)"
                "Bash(nix shell github:*)"
                "Bash(nix shell gitlab:*)"
                "Bash(nix shell git+*)"
                "Bash(nix shell http*)"
                "Bash(nix-shell *)"
                "Bash(npx *)"
                "Bash(uvx *)"
                "Bash(pipx *)"
                "Bash(go install *)"
                "Bash(xh *)"
              ]
              ++ askedViaNixpkgs;
              deny = [
                "Edit(~/nixos-config/flake.nix)"
                "Edit(~/nixos-config/flake.lock)"
                "Edit(~/nixos-config/**/_hardware.nix)"
                "Edit(//etc/**)"
                "Edit(//nix/**)"
                "Edit(~/.config/claude/settings.json)"
                "Bash(nix-env *)"
                "Bash(nix profile *)"
                "Bash(nix-channel *)"
                "Bash(nix registry add *)"
                "Bash(nix registry pin *)"
                "Bash(nix registry remove *)"
                "Bash(nix upgrade-nix *)"
                "Bash(systemctl enable *)"
                "Bash(systemctl disable *)"
                "Bash(systemctl mask *)"
                "Bash(systemctl edit *)"
                "Bash(systemctl --user enable *)"
                "Bash(systemctl --user disable *)"
                "Bash(systemctl --user mask *)"
                "Bash(systemctl --user edit *)"
                "Bash(flatpak install *)"
                "Bash(flatpak uninstall *)"
                "Bash(pip install *)"
                "Bash(* install -g *)"
                "Bash(* install --global *)"
                "Bash(* i -g *)"
                "Bash(* add -g *)"
                "Bash(* add --global *)"
                "Bash(* global add *)"
                "Bash(cargo install *)"
              ];
            };
          };
        };
      };
  };
}
