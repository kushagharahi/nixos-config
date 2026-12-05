{config, ...}: {
  services.flatpak = {
    enable = true;
    packages = [
      "org.mozilla.firefox"
      "org.signal.Signal"
      "dev.vencord.Vesktop"
    ];
    update.auto = {
      enable = true;
      onCalendar = "daily";
    };
    overrides.settings = {
      global = {
        Environment.TZ = config.time.timeZone;
      };
      "org.mozilla.firefox" = {
        Context.filesystems = [
          "xdg-download"
          "~/Downloads"
          "/nix/store:ro"
        ];
        Environment.TZ = config.time.timeZone;
      };
    };
  };
}
