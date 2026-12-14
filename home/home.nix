{
  inputs,
  outputs,
  lib,
  config,
  pkgs,
  ...
}:
{
  imports = [
    ./firefox.nix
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

  home.packages = with pkgs; [
    # CLI tools
    zsh                 # Shell
    fastfetch           # Pretty system fetch
    lsd                 # Pretty ls
    bat                 # Pretty cat
    delta               # Pretty diff
    dust                # Pretty du
    zoxide              # Fuzzy file navigation
    bottom              # System monitor
    traceroute          # traceroute
    nmap                # Network scanner
    zip                 # Make zip archives
    unzip               # Unmake zip archives
    pciutils            # lspci
    usbutils            # lsusb
    fd                  # Fuzzy find
    ripgrep             # Fuzzy grep
    jq                  # JSON processor
    calcurse            # Calendar
    pdftk               # PDF toolkit
    pandoc              # Document converter
    imagemagick         # Image manipulation suite
    playerctl           # Manage media players implementing the MPRIS dbus spec
    android-file-transfer# Transfer files from android devices.
    macchanger          # Spoof MACs
    smartmontools       # smartctl
    beancount           # accounting software
    wireguard-tools     # wg and wg-quick
    nvme-cli            # nvme
    pi-coding-agent     # LLM programming assistant
    ffmpeg              # godlike media tool
    neovim              # best editor
    ethtool             # ethtool
    sops                # secrets management
    age                 # encryption tool
    tree-sitter         # grammars

    # Environment
    kitty               # Terminal emulator
    wl-clipboard        # CLI interactions with wayland clipboard
    grim                # Grab images from wayland
    slurp               # Select region from wayland
    kanata              # Keymap rebinds
    wev                 # Keycode viewer
    hyprpicker          # Color picker
    localsend           # Share files between devices over wifi
    dunst               # Notification daemon
    udiskie             # Automount mass storage devices

    # GUI tools
    kdePackages.okular  # PDF viewer
    kdePackages.gwenview# Image viewer
    kdePackages.kdenlive # Video editor
    orca-slicer         # STL slicer
    meshlab             # Swiss army knife for meshes
    thunderbird         # Email client
    signal-desktop      # Messenger
    vlc                 # Media player
    inkscape            # Vector graphics editor
    qalculate-gtk       # Calculator
    krita               # Raster graphics editor
    libreoffice-qt      # Office suite
    ghidra              # Reverse engineering
    kicad               # EDA suite
    freecad-wayland     # CAD suite
    solvespace          # CAD suite
    blender             # Soft-body modelling
    openscad            # Solid object modeling language
    swappy              # Snapshot editor tool
    pavucontrol         # Volume control
    blueman             # Bluetooth control
    ungoogled-chromium  # Chromium-based browser
    klayout             # VLSI layout

    # Devtools
    rustup                                      # rust
    texlive.combined.scheme-full                # LaTeX
    (python312.withPackages (
      ps:                                       # python
      with ps; [
        pip
        numpy
      ]
    ))
    uv                                          # python build system
    clang                                       # Cxx compiler, LSP
    clang-tools                                 # Cxx linter, formatter, etc
    elan                                        # L∃∀N
    typst                                       # Is LaTeX really that bad?
    hugo                                        # Site generator
    gnumake                                     # Good ol' make
    gdb                                         # good debugger
    nixfmt                                      # nix formatter
    nodejs-slim_latest                          # hideous, used mostly for treesitter parsers

    # Language servers
    texlab                                      # LaTeX lsp
    lua-language-server                         # lua lsp
    nixd                                        # nix-lang lsp
    ruff                                        # python linter
    ty                                          # python type checker + lsp
    tinymist                                    # typst lsp
    beancount-language-server                   # beancount lsp
    typescript-language-server                  # typescript lsp
    tailwindcss-language-server                 # tailwind lsp
    superhtml                                   # html lsp

    # Fonts
    inconsolata
    nerd-fonts.symbols-only

    # games
    endless-sky                                 # Trading game
    prismlauncher                               # Minecraft launcher

    # One of the earliest memories I have is of of writing this program in the
    # LOGO language.
    #
    #   repeat 36 [repeat 360 [forward 1 right 1] right 10]
    #
    # If you are reading this, try it out yourself!
    # ucblogo
  ];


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
        ".config/hypr/hyprland.conf"                = "hypr/hyprland.conf";
        ".config/waybar/config.jsonc"               = "waybar/config.jsonc";
        ".config/waybar/style.css"                  = "waybar/style.css";
        ".config/dunst/dunstrc"                     = "dunst/dunstrc";
        ".pi/agent/keybindings.json"                = "pi/agent/keybindings.json";
        ".pi/agent/extensions/vim-mode.ts"          = "pi/agent/extensions/vim-mode.ts";
      } // {
        # jai's default config strips *_API_KEY, so re-export it.
        #
        # Also expose the directory containing the Wayland socket hard link
        # created by the pi wrapper below.  jai's `dir` option only accepts
        # directories, so exposing the socket directly would require sharing
        # all of $XDG_RUNTIME_DIR (including D-Bus and Docker sockets).
        ".jai/pi.conf".text = ''
          conf .defaults
          setenv OPENROUTER_API_KEY=''${OPENROUTER_API_KEY}
          dir! ''${XDG_RUNTIME_DIR}/pi-clipboard
        '';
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

      # Run pi inside a jai jail and inject the OpenRouter
      # API key from sops-nix as an environment variable.
      pi() {
        local runtime_dir="''${XDG_RUNTIME_DIR:-/run/user/$UID}"
        local clip_dir="$runtime_dir/pi-clipboard"
        local wayland_socket="''${WAYLAND_DISPLAY:-wayland-0}"

        # WAYLAND_DISPLAY may already be an absolute socket path.
        [[ $wayland_socket = /* ]] || wayland_socket="$runtime_dir/$wayland_socket"

        # jai can only export directories.  Hard-link the compositor's
        # Wayland socket into a directory that pi.conf exposes. This gives 
        # wl-copy/wl-paste clipboard access without the rest of
        # $XDG_RUNTIME_DIR.
        mkdir -p "$clip_dir"
        local -a jail_env=( "OPENROUTER_API_KEY=$(cat ${config.sops.secrets."openrouter_api_key".path})" )
        if [[ -S $wayland_socket ]] && ln -f "$wayland_socket" "$clip_dir/wayland"; then
          jail_env+=( "WAYLAND_DISPLAY=$clip_dir/wayland" )
        else
          rm -f "$clip_dir/wayland"
        fi

        command env -u WAYLAND_DISPLAY "''${jail_env[@]}" jai pi "$@"
      }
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

  sops.secrets."openrouter_api_key" = { };
}
