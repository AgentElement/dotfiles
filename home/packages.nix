{ pkgs }:
with pkgs;
[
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
  which               # Locate a command
  curl                # curl
  wget                # wget
  yt-dlp              # youtube downloader
  calcurse            # Calendar
  pdftk               # PDF toolkit
  pandoc              # Document converter
  poppler-utils       # pdftotext
  imagemagick         # Image manipulation suite
  playerctl           # Manage media players implementing the MPRIS dbus spec
  android-file-transfer# Transfer files from android devices.
  macchanger          # Spoof MACs
  smartmontools       # smartctl
  beancount           # accounting software
  wireguard-tools     # wg and wg-quick
  nvme-cli            # nvme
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
  tutanota-desktop    # tuta email client

  # Devtools
  rustup                                      # rust
  texlive.combined.scheme-full                # LaTeX
  (python312.withPackages (
    ps:                                       # python
    with ps; [
      pip
      numpy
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
]
