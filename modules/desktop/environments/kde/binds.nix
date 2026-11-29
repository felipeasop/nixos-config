{
  den.aspects.kde = {
    homeManager = {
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

          "services/plasma-manager-commands.desktop" = {
            "launch-terminal" = "Meta+Return";
            "launch-foot" = "Meta+Shift+Return";
            "launch-file-manager-terminal" = "Meta+E";
            "launch-file-manager" = "Meta+Shift+E";
            "launch-browser" = "Meta+B";
            "launch-browser-private" = "Meta+Shift+B";
            "launch-calculator" = "Calculator";
          };
        };

        hotkeys.commands = {
          "launch-terminal" = {
            name = "Launch Terminal";
            key = "Meta+Return";
            command = "xdg-terminal-exec";
          };
          "launch-foot" = {
            name = "Launch Terminal (foot)";
            key = "Meta+Shift+Return";
            command = "foot";
          };
          "launch-file-manager-terminal" = {
            name = "Launch File Manager (Terminal)";
            key = "Meta+E";
            command = "default-file-manager --terminal";
          };
          "launch-file-manager" = {
            name = "Launch File Manager";
            key = "Meta+Shift+E";
            command = "default-file-manager";
          };
          "launch-browser" = {
            name = "Launch Browser";
            key = "Meta+B";
            command = "default-browser";
          };
          "launch-browser-private" = {
            name = "Launch Browser (Private)";
            key = "Meta+Shift+B";
            command = "default-browser --private";
          };
          "launch-calculator" = {
            name = "Launch Calculator";
            key = "Calculator";
            command = "qalculate-qt";
          };
        };
      };
    };
  };
}
