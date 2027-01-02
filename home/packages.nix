{ pkgs }:
let
  global = with pkgs; [
    # CLI tools
    zsh                 # Shell
    bottom              # System monitor
    traceroute          # traceroute
    nmap                # Network scanner
    zip                 # Make zip archives
    unzip               # Unmake zip archives
    fd                  # Fuzzy find
    ripgrep             # Fuzzy grep
    jq                  # JSON processor
    which               # Locate a command
    curl                # curl
    wget                # wget
    yt-dlp              # youtube downloader
    pdftk               # PDF toolkit
    pandoc              # Document converter
    poppler-utils       # pdftotext
    imagemagick         # Image manipulation suite
    beancount           # accounting software
    ffmpeg              # godlike media tool
    tree-sitter         # grammars

    # Devtools
    rustup                                      # rust
    texliveMedium                               # LaTeX
    (python3.withPackages (
      ps:                                       # python
      with ps; [
        pip
        numpy
        scipy
        playwright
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

    # GUI tools, though these can be useful through a cli
    orca-slicer                                 # STL slicer
    meshlab                                     # Swiss army knife for meshes
    ghidra                                      # Reverse engineering
    kicad                                       # EDA suite
    freecad-wayland                             # CAD suite
    solvespace                                  # CAD suite
    blender                                     # Soft-body modelling
    openscad                                    # Solid object modeling language
    klayout                                     # VLSI layout
    kdePackages.kdenlive                        # Video editor
    inkscape                                    # Vector graphics editor
    audacity                                    # Audio tool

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

    # One of the earliest memories I have is of of writing this program in the
    # LOGO language.
    #
    #   repeat 36 [repeat 360 [forward 1 right 1] right 10]
    #
    # If you are reading this, try it out yourself!
    # ucblogo
  ];

  interactive = with pkgs; [
    # CLI tools
    pciutils            # lspci
    usbutils            # lsusb
    calcurse            # Calendar
    playerctl           # Manage media players implementing the MPRIS dbus spec
    android-file-transfer# Transfer files from android devices.
    macchanger          # Spoof MACs
    smartmontools       # smartctl
    wireguard-tools     # wg and wg-quick
    nvme-cli            # nvme
    ethtool             # ethtool
    neovim              # best editor
    sops                # secrets management
    age                 # encryption tool
    fastfetch           # Pretty system fetch
    lsd                 # Pretty ls
    bat                 # Pretty cat
    delta               # Pretty diff
    dust                # Pretty du
    zoxide              # Fuzzy file navigation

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
    krita               # Raster graphics editor
    thunderbird         # Email client
    signal-desktop      # Messenger
    vlc                 # Media player
    qalculate-gtk       # Calculator
    libreoffice-qt      # Office suite
    swappy              # Snapshot editor tool
    pavucontrol         # Volume control
    blueman             # Bluetooth control
    ungoogled-chromium  # Chromium-based browser
    tutanota-desktop    # tuta email client
    obs-studio          # OBS

    # Fonts
    inconsolata
    nerd-fonts.symbols-only

    # games
    endless-sky         # Trading game
    prismlauncher       # Minecraft launcher
  ];
in
{
  inherit global interactive;
}
