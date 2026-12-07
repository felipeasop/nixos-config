{
  den.aspects.spotify = {
    homeManager = { pkgs, ... }: {
      home.packages = [ pkgs.spotify ];

      launchBinds.spotify = {
        key = "Mod+A";
        title = "Open Spotify";
        command = "spotify";
      };
    };
  };
}
