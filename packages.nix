{
  pkgs,
  lib,
  inputs,
  ...
}: let
  unstable-pkgs = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in {
  # Allow specific unfree packages
  nixpkgs.config.allowUnfreePredicate = pkg:
    builtins.elem (lib.getName pkg) [
      "spotify"
      "discord"
      "steam"
      "steam-original"
      "steam-unwrapped"
      "steam-run"
      "corefonts"
      "vista-fonts"
      "obsidian"
    ];

  # List your packages here
  home-manager.users.kusha = {
    # This MUST be an attribute set, not just a list
    home.packages = with pkgs; [
      # gui - free
      ente-auth
      gimp
      prusa-slicer
      vlc
      remmina
      runelite

      # gui - non-free
      spotify
      obsidian

      # cmd line
      kubectl
      kubernetes-helm
      amdgpu_top # TODO - probably move this into HW since it's HW specific.
      htop
      unzip
      yazi # file manager TUI
      gettext #envsubst

      # programming
      nixd # NIX LSP
      alejandra # NIX Code formatter

      # gaming
      r2modman

      # core (maybe this should be moved)
      gnomeExtensions.wireguard-vpn-extension
      (pkgs.symlinkJoin {
        name = "easyeffects-with-plugins";
        paths = [
          unstable-pkgs.easyeffects # Official modern version (no compiling)
          unstable-pkgs.x42-plugins # Matching autotune engine
          pkgs.lsp-plugins # Adds the deep vocoder engine
          pkgs.mda_lv2 # Adds the classic stompbox-style Talkbox
        ];
      })
    ];
  };
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
    dedicatedServer.openFirewall = false; # Open ports in the firewall for Source Dedicated Server
    localNetworkGameTransfers.openFirewall = false; # Open ports in the firewall for Steam Local Network Game Transfers
    extraCompatPackages = with pkgs; [
      proton-ge-bin
    ];
  };

  services.sunshine = {
    enable = true;
    autoStart = false;
    capSysAdmin = true; # Necessary for mouse/keyboard emulation
    openFirewall = true; # Opens 47984-47990, 48010, etc.
  };
}
