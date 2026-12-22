# This is your system's configuration file.
# Use this to configure your system environment (it replaces /etc/nixos/configuration.nix)
{
  inputs,
  lib,
  config,
  pkgs,
  ...
}:
{
  # You can import other NixOS modules here
  imports = [
    # If you want to use modules your own flake exports (from modules/nixos):
    # inputs.self.nixosModules.example

    # Or modules from other flakes (such as nixos-hardware):
    # inputs.hardware.nixosModules.common-cpu-amd
    # inputs.hardware.nixosModules.common-ssd
    inputs.nixos-hardware.nixosModules.lenovo-legion-16ach6h
    inputs.home-manager.nixosModules.home-manager
    inputs.nix-flatpak.nixosModules.nix-flatpak

    # You can also split up your configuration and import pieces of it here:
    # ./users.nix
    ./nexttrace

    # Import your generated (nixos-generate-config) hardware configuration
    ./hardware-configuration.nix
  ];

  nixpkgs = {
    # You can add overlays here
    overlays = [
      # Add overlays your own flake exports (from overlays and pkgs dir):
      inputs.self.overlays.additions
      inputs.self.overlays.modifications
      inputs.self.overlays.unstable-packages

      # You can also add overlays exported from other flakes:
      # neovim-nightly-overlay.overlays.default

      # Or define it inline, for example:
      # (final: prev: {
      #   hi = final.hello.overrideAttrs (oldAttrs: {
      #     patches = [ ./change-hello-to-hi.patch ];
      #   });
      # })
    ];
    # Configure your nixpkgs instance
    config = {
      # Disable if you don't want unfree packages
      allowUnfree = true;
    };
  };

  nix =
    let
      flakeInputs = lib.filterAttrs (_: lib.isType "flake") inputs;
    in
    {
      settings = {
        # Enable flakes and new 'nix' command
        experimental-features = [ "nix-command flakes" ];
        # Opinionated: disable global registry
        flake-registry = "";
        # Workaround for https://github.com/NixOS/nix/issues/9574
        nix-path = config.nix.nixPath;

        extra-trusted-users = [ "army" ];
      };
      # Opinionated: disable channels
      channel.enable = false;

      # Opinionated: make flake registry and nix path match flake inputs
      registry = lib.mapAttrs (_: flake: { inherit flake; }) flakeInputs;
      nixPath = lib.mapAttrsToList (n: _: "${n}=flake:${n}") flakeInputs;
    };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Bangkok";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "th_TH.UTF-8";
    LC_IDENTIFICATION = "th_TH.UTF-8";
    LC_MEASUREMENT = "th_TH.UTF-8";
    LC_MONETARY = "th_TH.UTF-8";
    LC_NAME = "th_TH.UTF-8";
    LC_NUMERIC = "th_TH.UTF-8";
    LC_PAPER = "th_TH.UTF-8";
    LC_TELEPHONE = "th_TH.UTF-8";
    LC_TIME = "th_TH.UTF-8";
  };

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.

  # mullvad-vpn
  services.mullvad-vpn.enable = true;

  # flatpak (for Sober = Roblox on Linux), declarative via nix-flatpak
  services.flatpak = {
    enable = true;
    remotes = [
      {
        name = "flathub";
        location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
      }
    ];
    packages = [ "org.vinegarhq.Sober" ];
    # Sober refuses to launch when outdated ("This version of Sober is outdated"),
    # so keep flatpaks current: on every rebuild + weekly timer.
    update.onActivation = true;
    update.auto = {
      enable = true;
      onCalendar = "weekly";
    };
  };

  # gamescope for roblox-gs (see home-manager/programs/sober). capSysNice lets it
  # raise its scheduling priority; without it gamescope warns
  # "No CAP_SYS_NICE ... Performance will be affected" and stutters on NVIDIA.
  programs.gamescope = {
    enable = true;
    capSysNice = true;
  };

  services.xserver.enable = true;

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  fonts.enableDefaultPackages = true;

  fonts.fontconfig = {
    defaultFonts = {
      serif = [
        "Noto Serif"
        "Noto Serif Thai"
      ];
      sansSerif = [
        "Noto Sans"
        "Noto Sans Thai"
      ];
    };
  };

  # Expose system fonts to flatpak (Sober) — flatpak only scans /usr/local/share/fonts,
  # which doesn't exist on NixOS. Bind-mount the nix font dir there.
  system.fsPackages = [ pkgs.bindfs ];
  fileSystems."/usr/local/share/fonts" = {
    device = "/run/current-system/sw/share/X11/fonts";
    fsType = "fuse.bindfs";
    options = [
      "ro"
      "resolve-symlinks"
      "x-gvfs-hide"
    ];
  };

  programs.fish.enable = true;
  programs.nix-ld.enable = true; # run generic Linux binaries (e.g. Zed LSP extensions)
  programs.nix-ld.libraries = with pkgs; [
    stdenv.cc.cc
    zlib
  ];
  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark;
  };

  # GNS3 network simulator backend. dynamips = Cisco IOS routers,
  # vpcs = lightweight virtual PCs, ubridge = packet bridging (setcap raw sockets).
  # docker + libvirtd (below) provide the qemu/container node backends.
  services.gns3-server = {
    enable = true;
    vpcs.enable = true;
    dynamips.enable = true;
    ubridge.enable = true;
  };

  home-manager = {
    extraSpecialArgs = { inherit inputs; };
    users = {
      # Import your home-manager configuration
      army = import ../home-manager/home.nix;
    };
  };

  networking.hostName = "a-legion";

  users.users."qemu-libvirtd".extraGroups = [
    "render"
    "video"
  ];

  users.users = {
    army = {
      isNormalUser = true;
      description = "tanatip";
      openssh.authorizedKeys.keys = [
      ];
      extraGroups = [
        "networkmanager"
        "wheel"
        "wireshark"
        "docker"
        "libvirtd"
        "ubridge"
      ];
      shell = pkgs.fish;
    };
  };

  environment.systemPackages = with pkgs; [
    gitlab-runner
    gns3-gui # GNS3 frontend; talks to services.gns3-server
    postgresql
    redis
    swtpm

    ### uninstalled
    # nodejs_20
    # pkgs.goose-cli

    ### moved to home-manager
    # bat
    # bruno
    # bruno-cli
    # goose
    # peco
    # putty
    # sqlc
    # sqlite
    # sqlitebrowser
    # tgpt
    # tor-browser
    # xclip

    ### redundant
    # docker  # "virtualisation.docker.enable = true;" already enabled docker
  ];

  #docker virtualisation
  virtualisation.docker.enable = true;

  virtualisation.libvirtd = {
    enable = true;
    qemu.swtpm.enable = true;
    qemu.runAsRoot = false;
  };
  virtualisation.spiceUSBRedirection.enable = true;

  services.tor = {
    enable = true;
    client.enable = true;

    relay.onionServices.myGoSite = {
      version = 3;
      map = [
        {
          port = 80;
          target = {
            addr = "127.0.0.1";
            port = 8080;
          };
        }
      ];
    };
  };

  # This setups a SSH server. Very important if you're setting up a headless system.
  # Feel free to remove if you don't need it.
  # services.openssh = {
  #   enable = true;
  #   settings = {
  #     # Opinionated: forbid root login through SSH.
  #     PermitRootLogin = "no";
  #     # Opinionated: use keys only.
  #     # Remove if you want to SSH using passwords
  #     PasswordAuthentication = false;
  #   };
  # };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  system.stateVersion = "25.11"; # Did you read the comment?
}
