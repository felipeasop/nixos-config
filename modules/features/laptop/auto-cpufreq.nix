{
  den.aspects.auto-cpufreq = {
    nixos = {
      services = {
        auto-cpufreq = {
          enable = true;
          settings = {
            battery = {
              governor = "powersave";
              energy_performance_preference = "power";
              turbo = "never";
              platform_profile = "low-power";
              enforce_platform_profile = false;
            };
            charger = {
              governor = "performance";
              energy_performance_preference = "performance";
              turbo = "auto";
              # "performance" é o modo Turbo do firmware, que nem todo notebook tem.
              platform_profile = "balanced-performance";
              enforce_platform_profile = false;
            };
          };
        };
        power-profiles-daemon.enable = false;
        upower.enable = true;
      };
    };
  };
}
