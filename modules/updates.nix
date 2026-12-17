{pkgs, ...}: {
  system.autoUpgrade = {
    enable = true;
    flake = "/home/kusha/nixos-config";
    flags = [
      "--update-input"
      "nixpkgs"
      "--update-input"
      "nixpkgs-unstable"
    ];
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

    # Keep flake.lock owned by kusha (runs even if nixos-rebuild fails after writing it)
    ExecStopPost = "${pkgs.coreutils}/bin/chown kusha:users /home/kusha/nixos-config/flake.lock";

    # Lowest possible CPU, I/O, and OOM priority
    Nice = 19;
    CPUSchedulingPolicy = "idle";
    IOSchedulingClass = "idle";
    OOMScoreAdjust = 1000;
  };
}
