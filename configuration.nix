{
  config,
  pkgs,
  inputs,
  ...
}:

let
  gamingPkgs = inputs.nix-gaming.packages.${pkgs.stdenv.hostPlatform.system};
in

{
  imports = [
    ./hardware-configuration.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  # cachyos kernel: xanmod base + asus-linux WMI patches (exposes ppt_fppt for GPU Dynamic Boost)
  boot.kernelPackages = pkgs.linuxPackages_cachyos;

  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  time.timeZone = "Asia/Kolkata";
  i18n.defaultLocale = "en_IN";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_IN";
    LC_IDENTIFICATION = "en_IN";
    LC_MEASUREMENT = "en_IN";
    LC_MONETARY = "en_IN";
    LC_NAME = "en_IN";
    LC_NUMERIC = "en_IN";
    LC_PAPER = "en_IN";
    LC_TELEPHONE = "en_IN";
    LC_TIME = "en_IN";
  };

  services.xserver.enable = true;
  services.xserver.xkb = { layout = "us"; variant = ""; };
  services.displayManager.sddm = { enable = true; wayland.enable = true; };
  services.desktopManager.plasma6.enable = true;

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = false;
    alsa.support32Bit = true;
    pulse.enable = true;
    lowLatency = {
      enable = true;
      quantum = 128;
      rate = 48000;
    };
  };

  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  hardware.graphics = { enable = true; enable32Bit = true; };

  # NVIDIA (ASUS ROG G513IC — PRIME offload, AMD iGPU + NVIDIA dGPU)
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = false;
    open = false;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
    prime = {
      offload = { enable = true; enableOffloadCmd = true; };
      amdgpuBusId = "PCI:6:0:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };

  services.asusd = { enable = true; };
  services.supergfxd.enable = true;
  systemd.services.supergfxd.path = [ pkgs.pciutils ];
  services.blueman.enable = true;
  services.power-profiles-daemon.enable = true;
  services.printing.enable = true;

  programs.firefox.enable = true;

  programs.wine = {
    enable = true;
    package = gamingPkgs.wine-tkg;
    ntsync = true;
  };

  programs.steam = {
    enable = true;
    gamescopeSession.enable = true;
    extraCompatPackages = with pkgs; [ proton-ge-bin ];
    platformOptimizations.enable = true;
  };
  programs.gamescope.enable = true;
  programs.gamemode = {
    enable = true;
    settings = {
      general = { renice = 10; ioprio = 0; };
      gpu = {
        apply_gpu_optimisations = "accept-responsibility";
        gpu_device = 0;
        nv_powermizer_mode = 1;
      };
    };
  };

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [ stdenv.cc.cc.lib ];
  };

  programs.fish.enable = true;

  virtualisation.docker.enable = true;

  users.users.akash = {
    isNormalUser = true;
    description = "Akash Lohar";
    extraGroups = [ "networkmanager" "wheel" "docker" ];
    packages = with pkgs; [ ];
    shell = pkgs.fish;
  };

  environment.systemPackages = with pkgs; [ nixfmt ];
  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    substituters = [ "https://nix-gaming.cachix.org" ];
    trusted-public-keys = [ "nix-gaming.cachix.org-1:nbjlureqMbRAxR1gJ/f3hxemL9svXaZF/Ees8vCUUs4=" ];
  };

  # chaotic-nyx cache + overlay (provides linuxPackages_cachyos)
  chaotic.nyx.cache.enable = true;

  fileSystems."/mnt/revolting" = {
    device = "/dev/disk/by-uuid/8feddff1-f054-43a4-bfad-cc853ced40ee";
    fsType = "btrfs";
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit gamingPkgs; };
    users.akash = import ./home.nix;
  };

  system.stateVersion = "25.11";
}
