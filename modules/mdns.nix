{
  flake.modules.nixos.mdns = {
    # Reflect mDNS across VLANs so IoT/guest devices can discover services
    services.avahi = {
      enable = true;
      reflector = true;
      allowInterfaces = [
        "lan"
        "iot"
        "dante"
      ];
      denyInterfaces = [
        "wan"
        "guest"
      ];
    };

    # systemd-resolved's own mDNS responder conflicts with Avahi
    services.resolved.settings.Resolve.MulticastDNS = false;
  };
}
