{
  default-apps.editor.graphical.zed-editor.desktopId = "dev.zed.Zed.desktop";

  den.aspects.zed-editor = {
    homeManager = { lib, pkgs, ... }: {
      stylix.targets.zed = {
        enable = true;
        fonts.enable = false;
      };

      launchBinds.zed-editor = {
        key = "Mod+Z";
        title = "Open Zed Editor";
        command = "zeditor";
      };

      programs.zed-editor = {
        enable = true;

        extensions = [ "toml" ];

        userSettings = {
          node = {
            path = lib.getExe pkgs.nodejs;
            npm_path = lib.getExe' pkgs.nodejs "npm";
          };

          buffer_font_family = "JetBrainsMono Nerd Font";
          ui_font_family = "JetBrainsMono Nerd Font";
          buffer_font_size = 14;
          ui_font_size = 14;

          soft_wrap = "editor_width"; # Texto quebra linha quando é muito grande
        };

        userKeymaps = [
          {
            context = "Workspace";
            bindings = {
              # Rebind para atalhos úteis que não funcionam com ABNT2
              "ctrl-'" = "terminal_panel::Toggle";
              "ctrl-\"" = "workspace::NewTerminal";
            };
          }
        ];
      };
    };
  };
}
