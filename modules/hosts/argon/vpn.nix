_: {
  flake.nixosModules.argon = {
    config,
    lib,
    pkgs,
    ...
  }: let
    mkTorGuardProfile = {
      id,
      interfaceName,
      listenPort,
      privateKeyEnvVar,
      address,
      peerPublicKey,
      endpoint,
      mtu ? 1390,
      dns ? "1.1.1.1;",
    }: {
      connection = {
        inherit id;
        type = "wireguard";
        interface-name = interfaceName;
        autoconnect = false;
      };

      wireguard = {
        inherit mtu;
        listen-port = listenPort;
        private-key = "$" + privateKeyEnvVar;
        private-key-flags = 0;
      };

      "wireguard-peer.${peerPublicKey}" = {
        inherit endpoint;
        allowed-ips = "0.0.0.0/0;";
        persistent-keepalive = 25;
      };

      ipv4 = {
        inherit dns;
        method = "manual";
        address1 = address;
        dns-search = "~.;";
        dns-priority = -1;
      };

      # TorGuard's WireGuard config is IPv4-only; while connected, block
      # external IPv6 with an unreachable default route so dual-stack
      # traffic fails over immediately to the IPv4 tunnel instead of leaking.
      ipv6 = {
        method = "manual";
        addr-gen-mode = "default";
        address1 = "fd00::2/128";
        route1 = "::/0,::,10";
        route1_options = "type=unreachable";
      };
    };
  in {
    environment.systemPackages = [pkgs.wireguard-tools];

    sops = {
      secrets = {
        "torguard/eu/private-key".restartUnits = ["NetworkManager-ensure-profiles.service"];
        "torguard/ch/private-key".restartUnits = ["NetworkManager-ensure-profiles.service"];
      };

      templates."torguard/env" = {
        restartUnits = ["NetworkManager-ensure-profiles.service"];
        content = lib.generators.toKeyValue {} {
          TORGUARD_EU_PRIVATE_KEY = config.sops.placeholder."torguard/eu/private-key";
          TORGUARD_CH_PRIVATE_KEY = config.sops.placeholder."torguard/ch/private-key";
        };
      };
    };

    systemd.services.NetworkManager-ensure-profiles = {
      after = ["sops-install-secrets.service"];
      wants = ["sops-install-secrets.service"];
    };

    networking.networkmanager.ensureProfiles = {
      environmentFiles = [config.sops.templates."torguard/env".path];

      profiles = {
        torguard-eu = mkTorGuardProfile {
          id = "TorGuard EU";
          interfaceName = "wg-tg-eu";
          listenPort = 53258;
          privateKeyEnvVar = "TORGUARD_EU_PRIVATE_KEY";
          address = "10.13.128.109/24";
          peerPublicKey = "faq0/+HZI+8Pf/I7QIuOSfJS6/ZtHcQ1HhEYEOiYOlQ=";
          endpoint = "91.132.197.192:1443";
        };

        torguard-ch = mkTorGuardProfile {
          id = "TorGuard Non-EU";
          interfaceName = "wg-tg-ch";
          listenPort = 59480;
          privateKeyEnvVar = "TORGUARD_CH_PRIVATE_KEY";
          address = "10.13.126.53/24";
          peerPublicKey = "WsgynqEM9Bo38vMvq4h5qmrcmw8uHEtJnY86ejqJwQQ=";
          endpoint = "195.206.105.47:1443";
        };
      };
    };
  };
}
