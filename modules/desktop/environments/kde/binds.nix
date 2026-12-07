{
  den.aspects.kde = {
    homeManager =
      { config, lib, ... }:
      let
        # Mesma sintaxe dos compositores, traduzida para os nomes de tecla do KDE.
        kdeKey = lib.replaceStrings [ "Mod" "XF86Calculator" ] [ "Meta" "Calculator" ];
        binds = lib.mapAttrs' (name: bind: lib.nameValuePair "launch-${name}" bind) config.launchBinds;
      in
      {
        programs.plasma = {
          krunner.shortcuts.launch = [
            "Meta+D"
            "Alt+Space"
            "Alt+F2"
            "Search"
          ];

          shortcuts = {
            kwin = {
              # Meta+D vai para o KRunner, como o launcher nos outros ambientes.
              "Show Desktop" = "none";
              "Switch to Desktop 1" = "Meta+1";
              "Switch to Desktop 2" = "Meta+2";
              "Switch to Desktop 3" = "Meta+3";
              "Switch to Desktop 4" = "Meta+4";
              "Window to Desktop 1" = "Meta+Ctrl+1";
              "Window to Desktop 2" = "Meta+Ctrl+2";
              "Window to Desktop 3" = "Meta+Ctrl+3";
              "Window to Desktop 4" = "Meta+Ctrl+4";
            };

            plasmashell = {
              "activate task manager entry 1" = "none";
              "activate task manager entry 2" = "none";
              "activate task manager entry 3" = "none";
              "activate task manager entry 4" = "none";
              "activate task manager entry 5" = "none";
              "activate task manager entry 6" = "none";
              "activate task manager entry 7" = "none";
              "activate task manager entry 8" = "none";
              "activate task manager entry 9" = "none";
              "activate task manager entry 10" = "none";
            };

            org_kde_powerdevil.powerProfile = "none";

            # Meta+Shift+E abre o gerenciador gráfico escolhido no host.
            "services/org.kde.dolphin.desktop"._launch = "none";

            "services/plasma-manager-commands.desktop" = lib.mapAttrs (_: bind: kdeKey bind.key) binds;
          };

          hotkeys.commands = lib.mapAttrs (_: bind: {
            name = bind.title;
            key = kdeKey bind.key;
            inherit (bind) command;
          }) binds;
        };
      };
  };
}
