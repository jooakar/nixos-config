{
  config,
  lib,
  pkgs,
  inputs,
  flakeRoot,
  hostname,
  username,
  ...
}:
let
  # Every public key in the directory may log in
  authorizedKeys = lib.filesystem.listFilesRecursive (flakeRoot + /config/ssh-keys);

in
{
  imports = [
    inputs.disko.nixosModules.disko
    inputs.agenix.nixosModules.default
    ./services
    ./apps
  ];

  options.joona.tailnet.cidrs = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [
      "100.64.0.0/10"
      "fd7a:115c:a1e0::/48"
    ];
    description = ''
      What the tailnet sources traffic from, and the whole of what a non-public
      vhost lets past.
    '';
  };

  config = {
    # System and Nix
    nixpkgs.hostPlatform = "x86_64-linux";
    nixpkgs.config.allowUnfree = true;
    nix.settings.experimental-features = [
      "flakes"
      "nix-command"
    ];
    nix.settings.trusted-users = [ username ];
    # Garbage collect during a build once the disk runs low, which the weekly
    # run alone did not prevent on the vps
    nix.settings.min-free = 2 * 1024 * 1024 * 1024;
    nix.settings.max-free = 6 * 1024 * 1024 * 1024;
    nix.optimise.automatic = true;
    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };
    system.stateVersion = "26.11";
    system.autoUpgrade = {
      enable = true;
      flake = "github:jooakar/nixos-config";
      dates = "weekly";
      randomizedDelaySec = "45min";
      allowReboot = false;
    };

    networking.hostName = hostname;
    time.timeZone = "Europe/Helsinki";
    i18n.defaultLocale = "en_US.UTF-8";

    boot.tmp.cleanOnBoot = true;
    boot.blacklistedKernelModules = [ "sctp" ];
    zramSwap.enable = true;
    swapDevices = [
      {
        device = "/swapfile";
        size = 4096;
      }
    ];

    # User(s). Keys only, so wheel must not need a password it does not have.
    users.mutableUsers = false;
    users.users.${username} = {
      isNormalUser = true;
      extraGroups = [ "wheel" ];
      shell = pkgs.fish;
      openssh.authorizedKeys.keyFiles = authorizedKeys;
    };
    users.users.root.openssh.authorizedKeys.keyFiles = authorizedKeys;
    security.sudo.wheelNeedsPassword = false;
    programs.fish.enable = true;

    # Services
    services.openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "prohibit-password";
      };
    };

    services.fail2ban = {
      enable = true;
      ignoreIP = [ "127.0.0.0/8" ] ++ config.joona.tailnet.cidrs;
    };

    services.tailscale = {
      enable = true;
      useRoutingFeatures = "client";
    };

    networking.firewall = {
      enable = true;
      allowedTCPPorts = [ 22 ];
      allowedUDPPorts = [ config.services.tailscale.port ];
      trustedInterfaces = [ "tailscale0" ];
    };
  };
}
