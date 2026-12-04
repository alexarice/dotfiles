{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: let
  # Discord is broken in nixos-unstable due to upstream nixpkgs issues;
  # pull it from nixpkgs master until the fix lands.
  master = import inputs.nixpkgs-master {
    inherit (pkgs) config;
    system = pkgs.stdenv.hostPlatform.system;
  };
in
  lib.mkIf (lib.elem config.machine ["desktop" "framework"]) {
    hm.home.packages = with pkgs; [
      # Web browsers
      firefox
      chromium

      # Communication
      thunderbird
      master.discord
      slack
      signal-desktop
      zulip

      # Media
      vlc
      spotify

      # Graphics & design
      gimp
      inkscape
      qview
      blender
      graphviz
    ];
  }
