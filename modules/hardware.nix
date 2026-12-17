{pkgs, ...}: {
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [mangohud];
    extraPackages32 = with pkgs; [mangohud];
  };

  services.xserver.videoDrivers = ["amdgpu"];

  # AMD Zen 4 / RX 6800 XT (0x1002:0x73bf) compute & DMA tuning:
  # - iommu=pt: IOMMU passthrough for host PCIe DMA (NVMe + amdgpu)
  # - amdgpu.ppfeaturemask: unlock RX 6800 XT OverDrive (mclk, undervolt, +15% power cap)
  # (Keep kernel default transparent_hugepage=madvise: 'always' causes kcompactd/allocstall
  # thrashing when 29 GiB of 32 GB RAM is filled with 4 KiB mmap model/Engram page cache.)
  boot.kernelParams = [
    "iommu=pt"
    "amdgpu.ppfeaturemask=0xfff7ffff" # Kernel default (0xfff7bfff) + OverDrive (0x4000) for +12% power cap; keeps GFXOFF idle sleep enabled and avoids 0xffffffff's non-default PP_GFX_DCS_MASK
  ];

  # Linux AMDGPU Controller daemon + GUI (handles COMPUTE profile, power cap, MCLK on boot/resume)
  services.lact = {
    enable = true;
    settings = {
      version = 7;
      daemon = {
        log_level = "info";
        admin_group = "wheel";
        disable_clocks_cleanup = false;
      };
      apply_settings_timer = 5;
      gpus."1002:73BF-1458:2328-0000:03:00.0" = {
        performance_level = "manual";
        power_profile_mode_index = 5; # COMPUTE
        power_cap = 295.0; # +12% over 264 W stock (max 303 W)
        max_memory_clock = 1050; # +5% GDDR6 bandwidth (stock 1000 MHz, max 1075 MHz)
        power_states.memory_clock = [3]; # Pin top MCLK P-state to prevent dual-monitor MCLK-switch flicker
      };
    };
  };

  # Propagate cgroup v2 MemoryLow down to user app.slice so llama-server.sh's
  # `systemd-run --user --scope -p MemoryLow=26G` actually protects mapped MoE weights
  # (effective memory.low is min(scope, ancestors) even with memory_recursiveprot).
  systemd.slices."user".sliceConfig.MemoryLow = "26G";
  systemd.slices."user-1000".sliceConfig.MemoryLow = "26G";
  systemd.services."user@".serviceConfig.MemoryLow = "26G";
  systemd.user.slices."app".sliceConfig.MemoryLow = "26G";
}
