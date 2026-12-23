# This file defines overlays
{ inputs, ... }:
{
  # Bring in custom packages from the 'pkgs' directory
  additions = final: prev: import ../pkgs final.pkgs;

  modifications = final: prev: {
    # Eddie's Network Lock shells out to nft/iptables, but the nixpkgs wrapper
    # only puts openssh/openvpn/stunnel on PATH. On NixOS the elevated helper
    # can therefore miss the firewall tools even though nftables is installed
    # system-wide, which makes every Network Lock mode unavailable.
    eddie = prev.eddie.overrideAttrs (oldAttrs: {
      # Let the CLI take credentials from EDDIE_LOGIN/EDDIE_PASSWORD, so the
      # wrapper can read them from sops instead of putting them in argv.
      patches = (oldAttrs.patches or [ ]) ++ [ ../pkgs/eddie-credentials-from-env.patch ];

      makeWrapperArgs = (oldAttrs.makeWrapperArgs or [ ]) ++ [
        "--prefix"
        "PATH"
        ":"
        (final.lib.makeBinPath [
          final.nftables
          final.iptables
        ])
      ];
    });

    # This overlay passes a few arguments to the signal-desktop binary
    # in the signal-desktop.desktop file. The postInstall hook executes
    # *before* the preFixup in
    #
    # https://github.com/NixOS/nixpkgs/blob/34621afb912baea67575c63836a11671e5ea2b0d/pkgs/applications/networking/instant-messengers/signal-desktop/generic.nix#L159
    #
    # and therefore instead of substituting /bin/signal-desktop,
    # we must substitute /opt/Signal/signal-desktop (the location that
    # signal-desktop expects to be placed)

    # signal-desktop = prev.signal-desktop.overrideAttrs (oldAttrs: {
    #   postInstall =
    #     (oldAttrs.postInstall or "")
    #     + ''
    #       substituteInPlace $out/share/applications/signal-desktop.desktop --replace-fail "/opt/Signal/signal-desktop" "/opt/Signal/signal-desktop --enable-features=UseOzonePlatform --ozone-platform=wayland"
    #     '';
    # });

    # rocmPackages = inputs.nixpkgs-stable.legacyPackages.${prev.system}.rocmPackages;
    # llama-cpp = inputs.nixpkgs-stable.legacyPackages.${prev.system}.llama-cpp;
  };
}
