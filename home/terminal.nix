{ lib, theme, ... }:

{
  programs.wezterm = {
    enable = true;
    extraConfig = ''
      local theme = ${lib.generators.toLua { } (lib.mapAttrs (_: c: "#${c}") theme.colors)}
    ''
    + builtins.readFile ./wezterm.lua;
  };

  programs.foot.enable = true;
}
