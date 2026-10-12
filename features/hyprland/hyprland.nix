{
  pkgs,
  inputs,
  ...
}:
{
  wayland.windowManager.hyprland = {
    enable = true;
    plugins = [
      inputs.hyprland-plugins.packages."${pkgs.system}".borders-plus-plus
    ];
    settings = {
      "$mainMod" = "ALT";
      "plugin:borders-plus-plus" = {
        add_borders = 1;
        "col.border_1" = "rgb(ffffff)";
        "col.border_2" = "rgb(2222ff)";
        border_size_1 = 10;
        border_size_2 = -1;
        natural_rounding = "yes";
      };
      bind = [
        "$mainMod, Return, exec, alacritty"
        "$mainMod, w, exec, zen-beta"
        "$mainMod ALT, Return, exec, nautilus"
      ];
    };
  };
}
