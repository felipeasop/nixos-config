{ inputs, ... }: {
  flake-file.inputs.git-hooks = {
    url = "github:cachix/git-hooks.nix";
    inputs = {
      nixpkgs.follows = "nixpkgs";
      # Só serve ao uso sem flakes (default.nix e shell.nix).
      flake-compat.follows = "";
    };
  };

  imports = [ inputs.git-hooks.flakeModule ];

  perSystem =
    {
      config,
      lib,
      pkgs,
      self',
      ...
    }:
    {
      devShells.default = config.pre-commit.devShell;

      pre-commit = {
        check.enable = false;
        settings = {
          package = pkgs.prek;

          hooks = {
            treefmt = {
              enable = true;
              entry = lib.mkForce (lib.getExe self'.formatter);
            };
            # O treefmt roda `statix fix`; este hook pega o que não tem correção automática.
            statix = {
              enable = true;
              settings.ignore = [ "**/_hardware.nix" ];
            };
            nix-style = {
              enable = true;
              entry = "${lib.getExe pkgs.ast-grep} scan --rule ${./nix-style.yml}";
              files = "\\.nix$";
              excludes = [ "_hardware\\.nix$" ];
            };
            commit-msg-style = {
              enable = true;
              entry = lib.getExe (
                pkgs.writeShellApplication {
                  name = "commit-msg-style";
                  text = ''
                    fail() {
                      printf 'commit-msg: %s\n' "$1" >&2
                      printf 'Modelo: "escopo: resumo no imperativo", linha vazia, corpo.\n' >&2
                      exit 1
                    }

                    msg=$(grep -v '^#' "$1" || true)
                    subject=$(head -n 1 <<<"$msg")

                    case "$subject" in
                      "Merge "* | "Revert "* | "fixup! "* | "squash! "*) exit 0 ;;
                    esac

                    scope='[a-z0-9][a-z0-9._/+-]*'
                    [[ $subject =~ ^$scope(,\ $scope)*:\ [^[:space:]] ]] || fail "assunto fora do formato"
                    (( ''${#subject} <= 72 )) || fail "assunto com mais de 72 caracteres"
                    [[ -z $(sed -n 2p <<<"$msg") ]] || fail "a segunda linha deve ficar vazia"
                    [[ -n $(tail -n +3 <<<"$msg" | tr -d '[:space:]') ]] || fail "corpo obrigatório"
                  '';
                }
              );
              stages = [ "commit-msg" ];
            };
          };
        };
      };
    };
}
