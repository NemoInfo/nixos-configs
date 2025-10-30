{ pkgs, ... }: {
  imports = [
    ./audio.nix
    ./hardware-configuration.nix
    ./hyprland.nix
    ./laptop.nix
    ./locale.nix
  ];

  # nix settings
  nixpkgs.config.allowUnfree = true;
  nixpkgs.config.cudaSupport = true;
  nix.settings = {
    experimental-features = "nix-command flakes";
    auto-optimise-store = true;
  };

  # virtualisation
  programs.virt-manager.enable = true;
  virtualisation = {
    podman.enable = true;
    libvirtd.enable = true;
  };

  # TODO: check if i actually need dconf 
  programs.dconf.enable = true;

  # packages
  environment.systemPackages = with pkgs; [
    home-manager
    neovim
    git
    wget
    libnotify
    jq
  ];

  # fonts
  fonts.packages = with pkgs; [ libertinus nerdfonts newcomputermodern ];

  # services
  services = {
    xserver = {
      enable = true;
      excludePackages = [ pkgs.xterm ];
    };
    printing.enable = true;
    flatpak.enable = true;
  };

  # logind
  services.logind.extraConfig = ''
    HandlePowerKey=ignore
    HandleLidSwitch=suspend
    HandleLidSwitchExternalPower=ignore
  '';

  networking = {
    hostName = "nixos";
    networkmanager.enable = true;
    firewall = rec {
      allowedTCPPortRanges = [{
        from = 1714;
        to = 1764;
      }];
      allowedUDPPortRanges = allowedTCPPortRanges;
    };
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings.General.Experimental = true;
  };

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/6BF5-7B00";
    fsType = "vfat";
  };

  fileSystems."/" = {
    device = "/dev/disk/by-uuid/54e2a738-bbb8-4a02-8d4d-869d5204f1a5";
    fsType = "ext4";
  };

  services.syncthing = {
    enable = true;
    openDefaultPorts = true;
    user = "aaron";
    configDir = "/home/aaron/.config/syncthing";
    settings = {
      gui = {
        user = "aaron";
        password = "n2e0m0o3";
      };
      devices = {
        ipad.id =
          "5TXZOVM-6H3VBNO-CV63ZNF-SV3G4GQ-MJLI4QY-Z5IPOAH-G7TWCXB-OMZAUQV";
        phone.id =
          "V27G7DT-V56JRVN-UDE4MHF-3HVD3TU-XQ4S55I-CHEQ4GF-PNMOFRO-4RQRLAH";
      };
      folders = {
        "Vault" = {
          path = "/home/aaron/Vault";
          devices = [ "ipad" "phone" ];
          ignorePerms = false;
          type = "sendreceive";
        };
      };
    };
    extraFlags = [ "--no-default-folder" ];
  };

  systemd.user.services.syncthing-notify = {
    description = "Notify when Syncthing folders finish syncing";
    after = [ "syncthing.service" ];
    wants = [ "syncthing.service" ];
    serviceConfig = {
      Environment = "PATH=/run/current-system/sw/bin/";
      ExecStart = "/home/aaron/.dotfiles/system/syncthing-sync.sh";
      Restart = "always";
      RestartSec = 10;
    };
    wantedBy = [ "default.target" ];
  };

  system.stateVersion = "24.05";
}
