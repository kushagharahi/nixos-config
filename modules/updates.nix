{pkgs, ...}: {
  # Trust local repos when nixos-upgrade runs as root (single-user desktop)
  programs.git = {
    enable = true;
    config.safe.directory = "*";
  };

  system.autoUpgrade = {
    enable = true;
    flake = "/home/kusha/nixos-config";
    operation = "boot";
    dates = "01:00";
    randomizedDelaySec = "15min";
    persistent = true;
  };

  systemd.services.nixos-upgrade.serviceConfig = {
    # Skip cleanly if llama-server or a Steam game (reaper) is running
    ExecCondition = pkgs.writeShellScript "nixos-upgrade-idle-check" ''
      ! ${pkgs.procps}/bin/pgrep -x 'llama-server|reaper' >/dev/null
    '';

    # Update nixpkgs & nixpkgs-unstable in flake.lock as kusha (preserves ownership & avoids deprecated --update-input)
    ExecStartPre = pkgs.writeShellScript "nixos-upgrade-update-lock" ''
      ${pkgs.util-linux}/bin/runuser -u kusha -- \
        ${pkgs.coreutils}/bin/env HOME=/home/kusha \
        ${pkgs.nix}/bin/nix --extra-experimental-features "nix-command flakes" \
        flake update nixpkgs nixpkgs-unstable --flake /home/kusha/nixos-config
    '';

    # Lowest possible CPU, I/O, and OOM priority
    Nice = 19;
    CPUSchedulingPolicy = "idle";
    IOSchedulingClass = "idle";
    OOMScoreAdjust = 1000;
  };
}
