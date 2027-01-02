{ config, pkgs, ... }:
let
  playwrightBrowsers = pkgs.playwright-driver.selectBrowsers {
    withFirefox = false;
    withWebkit = false;
    withFfmpeg = false;
  };

  # tools required by the sandbox itself
  sandboxPackages = with pkgs; [
    bashInteractive
    coreutils
    findutils
    gnugrep
    gnused
    gitMinimal
    pi-coding-agent
  ];
  # NixOS provides these through environment.defaultPackages on the host, but
  # the container only exposes packages explicitly linked into its buildEnv.
  basePackages = with pkgs; [
    bc
    bzip2
    cpio
    diffutils
    file
    gawk
    gnupatch
    gnutar
    gzip
    iproute2
    iputils
    less
    lsof
    man-db
    nano
    netcat-openbsd
    openssh
    openssl
    procps
    psmisc
    rsync
    strace
    time
    tmux
    tree
    util-linux
    vim
    which
    xz
    zstd
  ];
  # give pi access to the global tools shared with this system
  userPackages = (import ./packages.nix { inherit pkgs; }).global;
  root = pkgs.buildEnv {
    name = "pi-container-tools";
    paths = sandboxPackages ++ basePackages ++ userPackages;
    pathsToLink = [ "/bin" ];
  };
  image = pkgs.dockerTools.streamLayeredImage {
    name = "pi-local";
    contents = [
      root
      pkgs.dockerTools.fakeNss
      pkgs.dockerTools.binSh
      pkgs.dockerTools.usrBinEnv
      pkgs.dockerTools.caCertificates
      playwrightBrowsers
    ];
    extraCommands = ''
      mkdir -p tmp home/pi workspace
      chmod 1777 tmp
    '';
    config = {
      Entrypoint = [ "/bin/pi" ];
      WorkingDir = "/workspace";
      Env = [
        "HOME=/home/pi"
        "PATH=/bin"
        "SHELL=/bin/bash"
        "SSL_CERT_FILE=/etc/ssl/certs/ca-bundle.crt"
        "PLAYWRIGHT_BROWSERS_PATH=${playwrightBrowsers}"
      ];
    };
  };
in
{
  sops.secrets.openrouter_api_key = { };
  sops.secrets.tinfoil_api_key = { };
  home.packages = [
    (pkgs.writeShellApplication {
      name = "pi";
      runtimeInputs = [
        pkgs.docker-client
        pkgs.coreutils
      ];
      text = ''
        reject_workspace() {
          echo "pi: refusing workspace '$1': $2" >&2
          exit 1
        }

        workspace=$(pwd -P)

        # Docker's -v parser uses ':' and ','; an exotic directory name could
        # otherwise alter the mount specification.
        case "$workspace" in
          *:*|*,*|*$'\n'*)
            reject_workspace "$workspace" "path contains ':', ',' or a newline"
            ;;
        esac

        # Never expose host runtime/socket directories, system state, or other
        # users' homes to the agent.
        case "$workspace" in
          /|/run|/run/*|/tmp|/tmp/*|/etc|/etc/*|/proc|/proc/*|/sys|/sys/*|\
          /dev|/dev/*|/boot|/boot/*|/nix|/nix/*|/root|/root/*|\
          /usr|/usr/*|/bin|/bin/*|/sbin|/sbin/*|/lib|/lib/*|/lib32|/lib32/*|\
          /lib64|/lib64/*|/var|/var/*)
            reject_workspace "$workspace" "protected system path"
            ;;
        esac

        if [[ "$HOME/" == "''${workspace%/}/"* ]]; then
          reject_workspace "$workspace" "home or an ancestor of home"
        fi

        if [[ "$workspace" == /home/* && "$workspace" != "$HOME"/* ]]; then
          reject_workspace "$workspace" "another user's home"
        fi

        if [[ -n "''${XDG_RUNTIME_DIR:-}" ]]; then
          case "$workspace" in
            "$XDG_RUNTIME_DIR"|"$XDG_RUNTIME_DIR"/*)
              reject_workspace "$workspace" "XDG_RUNTIME_DIR contains runtime sockets"
              ;;
          esac
        fi

        if [[ "$workspace" == "$HOME/"* ]]; then
          rel="''${workspace#"$HOME"/}"
          first="''${rel%%/*}"

          case "$first" in
            .*)
              # ~/dotfiles is the intentional source tree; all other hidden
              # home directories contain credentials, cache, or app state.
              if [[ "$workspace" != "$HOME/dotfiles" && "$workspace" != "$HOME/dotfiles/"* ]]; then
                reject_workspace "$workspace" "hidden home directory"
              fi
              ;;
            secrets|serve)
              reject_workspace "$workspace" "private key or service-data directory"
              ;;
          esac
        fi

        # Container uid 0 maps to the invoking user on rootless Docker.
        security=$(docker info --format '{{json .SecurityOptions}}')
        if [[ $security != *name=rootless* ]]; then
          echo 'pi requires the rootless Docker daemon' >&2
          exit 1
        fi
        image=${image.imageName}:${image.imageTag}
        if ! docker image inspect "$image" >/dev/null 2>&1; then
          ${image} | docker load >&2
        fi

        project=$(printf '%s' "$workspace" | sha256sum)
        agent=/home/pi/.pi/agent
        args=(-i)
        if [[ -t 0 && -t 1 ]]; then args+=(-t); fi
        OPENROUTER_API_KEY=$(<${pkgs.lib.escapeShellArg config.sops.secrets.openrouter_api_key.path})
        export OPENROUTER_API_KEY
        args+=(-e OPENROUTER_API_KEY)
        TINFOIL_API_KEY=$(<${pkgs.lib.escapeShellArg config.sops.secrets.tinfoil_api_key.path})
        export TINFOIL_API_KEY
        args+=(-e TINFOIL_API_KEY)
        LLAMA_BASE_URL=https://llm.local.agentelement.net
        export LLAMA_BASE_URL
        args+=(-e LLAMA_BASE_URL)
        exec docker run --rm --cap-drop=ALL --security-opt=no-new-privileges \
          -v "$workspace:/workspace" -v "pi-state-''${project:0:24}:$agent" \
          -v "${../configs/pi/agent/settings.json}:$agent/settings.json:ro" \
          -v "${../configs/pi/agent/keybindings.json}:$agent/keybindings.json:ro" \
          -v "${../configs/pi/agent/models.json}:$agent/models.json:ro" \
          -v "${../configs/pi/agent/extensions/vim-mode.ts}:$agent/extensions/vim-mode.ts:ro" \
          "''${args[@]}" "$image" "$@"
      '';
    })
  ];
}
