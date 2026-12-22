{
  flake.modules.nixos.dhcp = {
    services.dnsmasq = {
      enable = true;
      # Prevent dnsmasq from also binding 127.0.0.8, which Unbound already owns.
      resolveLocalQueries = false;

      settings = {
        interface = [
          "lan"
          "guest"
          "iot"
          "dante"
        ];
        # dnsmasq silently adds "lo" to the interface list above; "lo" also
        # carries 127.0.0.8 (dns.nix), which Unbound already binds.
        except-interface = [ "lo" ];
        # Without this, dnsmasq binds the wildcard address regardless of
        # interface/except-interface, which would still collide with Unbound.
        bind-interfaces = true;

        # Don't forward unqualified names, and never answer with RFC1918
        # addresses for public names (the usual DNS-rebinding mitigation).
        domain-needed = true;
        bogus-priv = true;

        # Local devices resolve as <hostname>.local
        domain = "local";
        expand-hosts = true;
        local = "/local/";

        # Forward anything else to Unbound; don't read /etc/resolv.conf.
        no-resolv = true;
        server = [ "127.0.0.8" ];
        cache-size = 1000;

        dhcp-range = [
          "set:lan,10.0.2.100,10.0.2.254,24h"
          "set:guest,10.0.3.10,10.0.3.254,24h"
          "set:iot,10.0.4.10,10.0.4.254,24h"
          "set:dante,10.0.6.10,10.0.6.254,24h"
        ];

        dhcp-option = [
          # Each VLAN's own interface address is its gateway
          "tag:lan,option:router,10.0.2.1"
          "tag:guest,option:router,10.0.3.1"
          "tag:iot,option:router,10.0.4.1"
          "tag:dante,option:router,10.0.6.1"
          # Router's lan address is the DNS server for everyone
          "option:dns-server,10.0.2.1"
        ];

        dhcp-host = [
          # Nelson's Desktop PC
          "a8:a1:59:bc:e4:96,10.0.2.15"
          # Nelson's HomePod Mini
          "04:99:b9:b6:a1:83,10.0.2.16"
          # Cluster Node 1
          "e0:70:ea:cd:a6:2c,10.0.2.51"
          # Cluster Node 2
          "e0:70:ea:cd:a9:38,10.0.2.52"
          # Cluster Node 3
          "e0:70:ea:a5:e8:bc,10.0.2.53"
          # Cluster Node 4
          "bc:e9:2f:88:e2:39,10.0.2.54"
          # Onn Kiosk
          "7c:6c:f0:b1:30:c0,10.0.4.10"
        ];

        # Split-horizon: resolve locally-served subdomains to the router
        # instead of reaching out to the public records (Oracle jumphost).
        address = [
          "/ha.redbarn.casa/10.0.2.1"
          "/ma.redbarn.casa/10.0.2.1"
          "/netbox.redbarn.casa/10.0.2.1"
          "/unifi.redbarn.casa/10.0.2.1"
          # Forward to cluster
          "/nelsondane.com/10.0.2.50"
          "/cluster.nelsondane.com/10.0.2.50"
        ];
      };
    };

    # Retry bind on 10.0.2.1:53 until the LAN address exists at boot
    # instead of hitting the start limit and staying down.
    systemd.services.dnsmasq = {
      serviceConfig.RestartSec = "10";
      unitConfig.StartLimitIntervalSec = 0;
    };

    persistence.extraDirectories = [ "/var/lib/dnsmasq" ];
  };
}
