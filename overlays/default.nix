# This file defines overlays
{ inputs, ... }:
{
  # Bring in custom packages from the 'pkgs' directory
  additions = final: prev: import ../pkgs final.pkgs;

  modifications = final: prev: {
    # ah yes, unstable llm inference
    llama-cpp = prev.llama-cpp.overrideAttrs (old: {
      version = "1.2.0-unstable-2026-12-25";
      src = prev.fetchFromGitHub {
        owner = "ggml-org";
        repo = "llama.cpp";
        rev = "26d4e0308aaf6f47f3e44d93fd4086f0692ee86a"; # b13714
        hash = "sha256-582UvYFUXTHjpVBuL0Q6INJD5gElJaiXX9e7wwBIUKg=";
      };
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
