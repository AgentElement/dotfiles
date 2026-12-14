{ config, pkgs, ... }:
let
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
  # give pi access to all tools on this system
  userPackages = import ./packages.nix { inherit pkgs; };
  root = pkgs.buildEnv {
    name = "pi-container-tools";
    paths = sandboxPackages ++ userPackages;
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
        workspace=$(pwd -P)
        if [[ "$HOME/" == "''${workspace%/}/"* ]]; then
          echo 'pi cannot run in home or its parents' >&2
          exit 1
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
        exec docker run --rm --cap-drop=ALL --security-opt=no-new-privileges \
          -v "$workspace:/workspace" -v "pi-state-''${project:0:24}:$agent" \
          -v "${../configs/pi/agent/keybindings.json}:$agent/keybindings.json:ro" \
          -v "${../configs/pi/agent/models.json}:$agent/models.json:ro" \
          -v "${../configs/pi/agent/extensions/vim-mode.ts}:$agent/extensions/vim-mode.ts:ro" \
          "''${args[@]}" "$image" "$@"
      '';
    })
  ];
}
