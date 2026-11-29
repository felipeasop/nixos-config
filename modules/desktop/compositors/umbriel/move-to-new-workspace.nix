{
  den.aspects.umbriel = {
    homeManager =
      { lib, pkgs, ... }:
      let
        moveWindowToNewWorkspace = pkgs.writeShellApplication {
          name = "umbriel-move-window-to-new-workspace";
          runtimeInputs = with pkgs; [
            jq
            util-linux
          ];
          text = ''
            direction="''${1:-}"
            case "$direction" in
              up | down) ;;
              *)
                printf 'Uso: %s {up|down}\n' "$0" >&2
                exit 2
                ;;
            esac

            exec 9>"$XDG_RUNTIME_DIR/umbriel-move-window-to-new-workspace.lock"
            flock 9

            if ! info=$(
              umbriel workspaces --json | jq -er '
                first(.[] | select(.focused and .focused_window != "")) as $current
                | [
                    $current.index,
                    $current.named,
                    $current.window_count,
                    ([.[] | select(.output == $current.output) | .index] | max),
                    $current.output
                  ]
                | @tsv'
            ); then
              printf 'Não há uma janela focada para mover.\n' >&2
              exit 1
            fi
            IFS=$'\t' read -r current_index named window_count last_index output <<<"$info"

            # Sozinha num workspace dinâmico, a janela troca de lugar com o
            # vizinho: extraí-la deixaria a origem vazia, e ela sumiria.
            if [[ "$window_count" -eq 1 && "$named" == false ]]; then
              umbriel msg "workspace-move-$direction"
              exit
            fi

            if [[ "$direction" == up ]]; then
              target_index=$current_index
            else
              target_index=$((current_index + 1))
            fi

            # O Umbriel mantém um workspace vazio no fim de cada monitor e não tem
            # ação que mova um workspace para um índice: a janela vai para ele e
            # ele sobe uma posição por vez até o destino.
            umbriel msg window-move-to-workspace "$last_index" --output "$output"
            for ((index = last_index; index > target_index; index--)); do
              umbriel msg workspace-move-up
            done
          '';
        };

        spawn = direction: "spawn ${lib.getExe moveWindowToNewWorkspace} ${direction}";
        key = direction: {
          action = spawn direction;
          repeat = false;
        };
        wheel = direction: {
          action = spawn direction;
          cooldown_ms = 500;
        };
      in
      {
        programs.umbriel.settings.keybinds = {
          "Mod+Ctrl+Alt+J" = key "down";
          "Mod+Ctrl+Alt+K" = key "up";
          "Mod+Ctrl+Alt+Down" = key "down";
          "Mod+Ctrl+Alt+Up" = key "up";

          "Mod+Ctrl+Alt+WheelDown" = wheel "down";
          "Mod+Ctrl+Alt+WheelUp" = wheel "up";
        };
      };
  };
}
