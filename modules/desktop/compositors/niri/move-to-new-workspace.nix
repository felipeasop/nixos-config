{
  den.aspects.niri = {
    homeManager =
      { lib, pkgs, ... }:
      let
        moveWindowToNewWorkspace = pkgs.writeShellApplication {
          name = "niri-move-window-to-new-workspace";
          runtimeInputs = with pkgs; [
            jq
            niri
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

            exec 9>"$XDG_RUNTIME_DIR/niri-move-window-to-new-workspace.lock"
            flock 9

            if ! focused_window=$(niri msg -j focused-window | jq -cer '.'); then
              printf 'Não há uma janela focada para mover.\n' >&2
              exit 1
            fi

            IFS=$'\t' read -r window_id current_index named window_count last_index < <(
              jq -nr \
                --argjson window "$focused_window" \
                --argjson workspaces "$(niri msg -j workspaces)" \
                --argjson windows "$(niri msg -j windows)" '
                  ($workspaces[] | select(.id == $window.workspace_id)) as $current
                  | [
                      $window.id,
                      $current.idx,
                      ($current.name != null),
                      ([$windows[] | select(.workspace_id == $window.workspace_id)] | length),
                      ([$workspaces[] | select(.output == $current.output) | .idx] | max)
                    ]
                  | @tsv'
            )

            # Sozinha num workspace dinâmico, a janela troca de lugar com o
            # vizinho: extraí-la deixaria a origem vazia, e ela sumiria.
            if [[ "$window_count" -eq 1 && "$named" == false ]]; then
              niri msg action "move-workspace-$direction"
              exit
            fi

            if [[ "$direction" == up ]]; then
              target_index=$current_index
            else
              target_index=$((current_index + 1))
            fi

            # O Niri mantém um workspace vazio no fim de cada monitor: a janela
            # vai para ele e ele é reposicionado junto do workspace de origem.
            niri msg action move-window-to-workspace \
              --window-id "$window_id" \
              --focus true \
              "$last_index"

            niri msg action move-workspace-to-index --reference "$last_index" "$target_index"
          '';
        };

        spawn = direction: [
          (lib.getExe moveWindowToNewWorkspace)
          direction
        ];
        key = direction: {
          repeat = false;
          action.spawn = spawn direction;
        };
        wheel = direction: {
          cooldown-ms = 500;
          action.spawn = spawn direction;
        };
      in
      {
        programs.niri.settings.binds = {
          "Mod+Ctrl+Alt+J" = key "down" // {
            hotkey-overlay.title = "Move Window to New Workspace Down";
          };
          "Mod+Ctrl+Alt+K" = key "up" // {
            hotkey-overlay.title = "Move Window to New Workspace Up";
          };

          "Mod+Ctrl+Alt+Down" = key "down";
          "Mod+Ctrl+Alt+Up" = key "up";

          "Mod+Ctrl+Alt+WheelScrollDown" = wheel "down";
          "Mod+Ctrl+Alt+WheelScrollUp" = wheel "up";
        };
      };
  };
}
