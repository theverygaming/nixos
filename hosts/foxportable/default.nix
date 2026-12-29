{
  config,
  pkgs,
  flakeInputs,
  ...
}:

{
  imports = [
    ./sound.nix
    ./hardware-configuration.nix # hardware scan results

    ../../common
    ../../users
  ];

  custom.profiles.desktop.enable = true;

  custom.desktop.gnome.enable = true;
  custom.desktop.sway.enable = true;

  custom.public_webserver.enable = true;

  # Bootloader.
  boot.loader = {
    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot/efi";
    };
    systemd-boot.enable = true;
  };

  # Networking
  networking.hostName = "foxportable";
  networking.networkmanager.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable touchpad support
  services.libinput.enable = true;

  # To be sorted in seperate file lmao

  environment.variables = {
    SUDO_PROMPT = "enter your password to the :3 organisation -> ";
    EDITOR = "nano";
  };

  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = pkgs.pinentry-curses;
    enableSSHSupport = true;
  };

  # this is a thinkpad meow!!
  # https://www.reddit.com/r/NixOS/comments/1d1v6ev/comment/l603nyi
  powerManagement.powertop.enable = true; # enable powertop auto tuning on startup.

  services.system76-scheduler.settings.cfsProfiles.enable = true; # Better scheduling for CPU cycles - thanks System76!!!
  services.thermald.enable = true; # Enable thermald, the temperature management daemon. (only necessary if on Intel CPUs)
  services.power-profiles-daemon.enable = false; # Disable GNOMEs power management
  services.tlp = {
    # Enable TLP (better than gnomes internal power manager)
    enable = true;
    settings = {
      # sudo tlp-stat or tlp-stat -s or sudo tlp-stat -p
      CPU_BOOST_ON_AC = 1;
      CPU_BOOST_ON_BAT = 0;
      CPU_HWP_DYN_BOOST_ON_AC = 1;
      CPU_HWP_DYN_BOOST_ON_BAT = 0;
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
      CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "balance_power";
      START_CHARGE_THRESH_BAT0 = 70;
      STOP_CHARGE_THRESH_BAT0 = 80;
    };
  };

  # i just want to build stuff for the aarch64 VPS...
  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];

  sops.defaultSopsFile = flakeInputs.secrets + "/empty.yaml";
  sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];

  # The laptop has 16GB of RAM. We NEED memory compression to survive in this economy
  # windows users when their CPU usage skyrockets from memory comprssion-
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 80; # in this economy....
  };
  boot.kernel.sysctl = {
    "vm.page-cluster" = 0; # do not read any extra pages ahead from swap to avoid overhead
  };

  system.stateVersion = "25.05";

  # avahi??? On the laptop that's on the PUBLIC internet at 40C3?? Surely not
  services.avahi.enable = false;
  # and no SSH either, thanks
  services.openssh.enable = false;
}
