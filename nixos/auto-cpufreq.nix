{
  config,
  libs,
  pkgs,
  ...
}:
{
  services.auto-cpufreq.enable = true;
  services.auto-cpufreq.settings = {
    battery = {
      governor = "powersave";
      turbo = "never";
      energy_performance_preference = "power";
      scaling_max_freq = 1200000;
    };
    charger = {
      governor = "powersave";
      turbo = "never";
      energy_performance_preference = "power";
      # scaling_max_freq = 3800000;
    };
  };
  powerManagement = {
    enable = true;
    powertop.enable = true;
  };
}
