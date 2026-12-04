{ den, ... }: {
  den.aspects.system-monitor = {
    includes = [ den.aspects.foot ];

    homeManager =
      { config, pkgs, ... }:
      let
        tmuxConf = pkgs.writeText "system-monitor.tmux.conf" ''
          set -g status off
          set -g mouse on
          set -g destroy-unattached on
          set -s escape-time 0
        '';
      in
      {
        home.packages = [
          pkgs.nvtop
          (pkgs.writeShellApplication {
            name = "system-monitor";
            runtimeInputs = [
              config.programs.foot.package
              pkgs.tmux
              pkgs.btop
              pkgs.nvtop
            ];
            text = ''
              exec foot --app-id system-monitor --maximized \
                tmux -L system-monitor -f ${tmuxConf} new-session btop \; split-window -h nvtop
            '';
          })
        ];
      };
  };
}
