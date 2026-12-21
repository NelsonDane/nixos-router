{
  flake.modules.nixos.mdns = {
    # Reflect mDNS across VLANs so IoT/guest devices can discover services
    services.avahi = {
      enable = true;
      settings = {
        reflector.enable-reflector = true;
        server = {
          allow-interfaces = [
            "lan"
            "iot"
            "dante"
          ];
          deny-interfaces = [
            "wan"
            "guest"
          ];
        };
      };
    };

    # systemd-resolved's own mDNS responder conflicts with Avahi
    services.resolved.settings.Resolve.MulticastDNS = false;
  };
}
