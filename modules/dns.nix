{
  flake.modules.nixos.dns = {
    # https://casualcompute.com/posts/ad-blocking-recursive-dns-for-nixos/

    # Loopback address for DNS
    systemd.network.networks."00-lo" = {
      matchConfig.Name = "lo";
      networkConfig.Address = "127.0.0.8/8";
    };

    # Unbound DNS caching/recursive resolver
    services.unbound = {
      enable = true;
      localControlSocketPath = "/run/unbound/unbound.ctl";
      settings.server = {
        interface = [ "127.0.0.8" ];
        do-ip4 = true;
        do-ip6 = false;

        prefetch = true;
        cache-max-ttl = 3600;
        cache-max-negative-ttl = 300;
        serve-original-ttl = true;
        num-threads = 4;
      };
    };
  };
}
