# Shell and CLI tools.
{ pkgs, theme, ... }:

let
  starshipPlain = pkgs.runCommand "starship-plain-text-symbols.toml" { } ''
    ${pkgs.starship}/bin/starship preset plain-text-symbols -o $out
  '';
in
{
  xdg.configFile.fastfetch.source = ./fastfetch;

  home = {
    sessionPath = [ "$HOME/.local/bin" ];

    packages = with pkgs; [
      fastfetch
      ffmpeg
      poppler-utils
      python3
      imagemagick
      uv
    ];
  };

  programs = {
    eza = {
      enable = true;
      icons = "auto";
      theme = with theme.filecolors; {
        filekinds = {
          directory = {
            foreground = directory;
            is_bold = true;
          };
          executable = {
            foreground = executable;
            is_bold = true;
          };
          symlink.foreground = symlink;
        };
        links = {
          normal.foreground = symlink;
          multi_link.foreground = symlink;
          broken.foreground = orphan;
        };
        broken_symlink.foreground = orphan;
      };
    };

    fish = {
      enable = true;
      interactiveShellInit = ''
        set -g fish_greeting
        set -g fish_color_command --bold green

        if test "$XDG_SESSION_TYPE" = tty
            set -gx STARSHIP_CONFIG ${starshipPlain}
        end
      '';
      shellAliases = {
        l = "eza -l";
        g = "git";
        c = "clear";
      };
    };

    starship.enable = true;
  };
}
