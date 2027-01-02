{
  inputs,
  outputs,
  lib,
  config,
  pkgs,
  ...
}:
let
  playwrightBrowsers = pkgs.playwright-driver.selectBrowsers {
    withFirefox = false;
    withWebkit = false;
    withFfmpeg = false;
  };
in
{
  imports = [
    ./firefox.nix
    ./pi.nix
  ];

  home.username = "agentelement";
  home.homeDirectory = "/home/agentelement";

  # First home-manager release this config is compatible with. Do not change.
  home.stateVersion = "23.11"; # Please read the comment before changing.

  nixpkgs = {
    overlays = [
      outputs.overlays.additions
      outputs.overlays.modifications
    ];
  };

  # Keep the host and Pi sandbox tool sets in sync.
  home.packages =
    let
      packageSets = import ./packages.nix { inherit pkgs; };
    in
    packageSets.global ++ packageSets.interactive;

  home.pointerCursor = {
    name = "phinger-cursors-light";
    package = pkgs.phinger-cursors;
    size = 24;
    gtk.enable = true;
  };

  fonts.fontconfig.enable = true;

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file =
    builtins.mapAttrs
      (key: value: {
        # symlink ~/dotfiles/configs/{value} to ~/{key}
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/configs/${value}";
      })
      {
        ".old_zshrc"                                = "zsh/zshrc";
        ".p10k.zsh"                                 = "zsh/p10k.zsh";
        ".config/sway/config"                       = "sway/config";
        ".config/nvim/init.lua"                     = "nvim/init.lua";
        ".config/nvim/lua/cmp_config.lua"           = "nvim/lua/cmp_config.lua";
        ".config/nvim/lua/keybindings.lua"          = "nvim/lua/keybindings.lua";
        ".config/nvim/lua/lsp.lua"                  = "nvim/lua/lsp.lua";
        ".config/nvim/lua/plugin_config.lua"        = "nvim/lua/plugin_config.lua";
        ".config/nvim/lua/plugins.lua"              = "nvim/lua/plugins.lua";
        ".config/nvim/ftplugin/rust.lua"            = "nvim/ftplugin/rust.lua";
        ".config/nvim/lazy-lock.json"               = "nvim/lazy-lock.json";
        ".config/kitty/kitty.conf"                  = "kitty/kitty.conf";
        ".config/i3status-rust/config.toml"         = "i3status-rust/config.toml";
        ".config/i3status-rust/icons/icon.toml"     = "i3status-rust/icons/icon.toml";
        ".config/i3status-rust/themes/theme.toml"   = "i3status-rust/themes/theme.toml";
        ".config/git/config"                        = "git/config";
        ".config/gdb/gdbinit"                       = "gdb/gdbinit";
        ".config/fuzzel/fuzzel.ini"                 = "fuzzel/fuzzel.ini";
        ".config/bg/earth.jpg"                      = "bg/earth.jpg";
        ".config/kanata/kanata.kbd"                 = "kanata/kanata.kbd";
        ".config/hypr/hyprland.lua"                 = "hypr/hyprland.lua";
        ".config/waybar/config.jsonc"               = "waybar/config.jsonc";
        ".config/waybar/style.css"                  = "waybar/style.css";
        ".config/dunst/dunstrc"                     = "dunst/dunstrc";
      };

  # Launcher
  programs.fuzzel.enable = true;

  # Status bar
  programs.waybar.enable = true;

  # Fuzzy finding
  programs.fzf.enable = true;

  # Best editor
  # programs.neovim.enable = true;

  # Enable zsh and source the original .zshrc
  programs.zsh = {
    initContent = ''
      source ~/.old_zshrc
    '';
    enable = true;
  };

  gtk = {
    enable = true;
    theme = {
      package = pkgs.gnome-themes-extra;
      name = "Adwaita-dark";
    };
    font = {
      size = 9;
      name = "Noto Sans";
    };
  };

  qt = {
    enable = true;
    style = {
      package = pkgs.adwaita-qt;
      name = "adwaita-dark";
    };
  };

  home.sessionVariables = {
    EDITOR = "nvim";
    XDG_CURRENT_DESKTOP = "Hyprland";
    BROWSER = "firefox";
    # Nix packages Playwright browsers separately from the Python library.
    PLAYWRIGHT_BROWSERS_PATH = "${playwrightBrowsers}";
  };

  # Always open links and HTML files in Firefox, even with Chromium installed.
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = [ "firefox.desktop" ];
      "application/xhtml+xml" = [ "firefox.desktop" ];
      "x-scheme-handler/http" = [ "firefox.desktop" ];
      "x-scheme-handler/https" = [ "firefox.desktop" ];
      "x-scheme-handler/about" = [ "firefox.desktop" ];
      "x-scheme-handler/unknown" = [ "firefox.desktop" ];
      # Keep Signal's existing URI handlers.
      "x-scheme-handler/sgnl" = [ "signal.desktop" ];
      "x-scheme-handler/signalcaptcha" = [ "signal.desktop" ];
    };
  };

  # Media control for mpris-compatible media players (mpv, firefox, etc)
  services.mpris-proxy.enable = true;

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  sops = {
    age.keyFile = "/home/agentelement/.config/sops/age/keys.txt"; # must have no password!
    defaultSopsFile = ../configs/secrets/secrets.yaml;
  };
}
