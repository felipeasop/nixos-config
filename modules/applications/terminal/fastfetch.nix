# Config custom: logo NixOS em ASCII e ícones Nerd Font nas chaves.
{ lib, ... }:
let
  esc = builtins.fromJSON ''"\u001b"'';
  fg = name: "{#${name}}";
  vendorFg = "${esc}[@VENDOR@m";
  gpuFormat = "{name} · {type}";
  frame = fg "cyan";
  text = fg "default";
  section =
    title: entries:
    let
      last = lib.length entries - 1;
    in
    [
      "break"
      {
        type = "custom";
        format = "${frame}╭─ ${title}";
      }
    ]
    ++ lib.imap0 (
      i:
      {
        icon,
        color,
        label,
        ...
      }@entry:
      removeAttrs entry [
        "icon"
        "color"
        "label"
      ]
      // {
        key = "${frame}${if i == last then "╰─ " else "│  "}${color}${icon}  ${text}${label}";
      }
    ) entries;
in
{
  den.aspects.fastfetch = {
    homeManager =
      { config, pkgs, ... }:
      let
        fastfetch = lib.getExe pkgs.fastfetch;
        settings = pkgs.writeText "fastfetch.json" (builtins.toJSON config.programs.fastfetch.settings);
        probe = pkgs.writeText "fastfetch-probe.json" (
          builtins.toJSON {
            logo.type = "none";
            display.separator = "\t";
            modules = [
              {
                type = "cpu";
                key = "cpu";
                format = "{vendor}";
              }
              {
                type = "gpu";
                key = "gpu";
                format = "{vendor}\t${gpuFormat}";
              }
            ];
          }
        );
        # O fastfetch não colore linha a linha: o wrapper pinta CPU e GPUs pelo fabricante
        # e troca a entrada de GPU por uma linha por placa.
        wrapper = pkgs.writeShellApplication {
          name = "fastfetch";
          runtimeInputs = [ pkgs.jq ];
          text = ''
            for arg; do
              case "$arg" in
                -c | --config | --load-config) exec ${fastfetch} "$@" ;;
              esac
            done

            color() {
              case "''${1,,}" in
                *nvidia*) echo 32 ;;
                *amd*) echo 31 ;;
                *intel*) echo 34 ;;
                *) echo 37 ;;
              esac
            }

            cpu=37
            gpus=()
            while IFS=$'\t' read -r module vendor name; do
              case "$module" in
                cpu) cpu=$(color "$vendor") ;;
                gpu) gpus+=("$(color "$vendor")" "$name") ;;
              esac
            done < <(${fastfetch} --pipe true -c ${probe})

            config="''${XDG_RUNTIME_DIR:-/tmp}/fastfetch.json"
            jq --arg cpu "$cpu" --args '
              [range(0; $ARGS.positional | length; 2) as $i | $ARGS.positional[$i:$i + 2]] as $gpus
              | .modules |= map(
                  if (.type? // null) == "cpu" then
                    .key |= sub("@VENDOR@"; $cpu)
                  elif (.type? // null) == "gpu" then
                    .key as $key
                    | $gpus[] as [$color, $name]
                    | { type: "custom", key: ($key | sub("@VENDOR@"; $color)), format: $name }
                  else
                    .
                  end
                )
            ' "''${gpus[@]}" < ${settings} > "$config"

            exec ${fastfetch} -c "$config" "$@"
          '';
        };
      in
      {
        programs.fastfetch = {
          enable = true;
          package = pkgs.symlinkJoin {
            name = "fastfetch-vendor-colors";
            paths = [
              wrapper
              pkgs.fastfetch
            ];
          };
          settings = {
            logo = {
              source = "NixOS";
              padding = {
                top = 1;
                left = 2;
                right = 3;
              };
            };
            display = {
              separator = "  ";
              color.keys = "default";
              percent.color = {
                green = "green";
                yellow = "yellow";
                red = "red";
              };
              key.width = 19;
            };
            modules = [
              "break"
              {
                type = "title";
                format = "{#green}{user-name}{#light_black}@{#cyan}{host-name}";
              }
            ]
            ++ section "sistema" [
              {
                type = "os";
                icon = "";
                color = fg "blue";
                label = "Sistema";
                format = "NixOS {version}";
              }
              {
                type = "kernel";
                icon = "";
                color = fg "white";
                label = "Kernel";
                format = "{release}";
              }
              {
                type = "disk";
                icon = "󰃭";
                color = fg "red";
                label = "Instalado";
                folders = "/";
                format = "{create-time:10} ({days} dias)";
              }
              {
                type = "uptime";
                icon = "";
                color = fg "cyan";
                label = "Ligado há";
              }
            ]
            ++ section "máquina" [
              {
                type = "board";
                icon = "󰌢";
                color = fg "green";
                label = "Placa-mãe";
                format = "{vendor} {name}";
              }
              {
                type = "cpu";
                icon = "";
                color = vendorFg;
                label = "CPU";
                format = "{name} · {cores-physical}C/{cores-logical}T · até {freq-max}";
              }
              {
                type = "gpu";
                icon = "󰢮";
                color = vendorFg;
                label = "GPU";
                format = gpuFormat;
              }
              {
                type = "disk";
                icon = "󰋊";
                color = fg "white";
                label = "Disco";
                format = "{mountpoint} · {size-used} / {size-total} ({size-percentage})";
              }
              {
                type = "battery";
                icon = "󰁹";
                color = fg "green";
                label = "Bateria";
                format = "{capacity} · {status}";
                # Limiares invertidos: carga alta fica verde, baixa fica vermelha.
                percent = {
                  green = 50;
                  yellow = 20;
                };
              }
              {
                type = "memory";
                icon = "";
                color = fg "yellow";
                label = "Memória";
                format = "{used} / {total} ({percentage})";
              }
            ]
            ++ section "ambiente" [
              {
                type = "de";
                icon = "";
                color = fg "blue";
                label = "Desktop";
              }
              {
                type = "wm";
                icon = "󰖯";
                color = fg "cyan";
                label = "Compositor";
              }
              {
                type = "theme";
                icon = "󰔎";
                color = fg "magenta";
                label = "Tema";
              }
              {
                type = "display";
                icon = "󰍹";
                color = fg "cyan";
                label = "Tela";
                format = "{width}x{height} · {type}";
              }
              {
                type = "terminalfont";
                icon = "";
                color = fg "white";
                label = "Fonte";
                format = "{name} · {size}";
              }
              {
                type = "shell";
                icon = "";
                color = fg "light_black";
                label = "Shell";
              }
              {
                type = "terminal";
                icon = "";
                color = fg "green";
                label = "Terminal";
              }
            ]
            ++ [
              "break"
              {
                type = "colors";
                symbol = "circle";
              }
              "break"
            ];
          };
        };
      };
  };
}
