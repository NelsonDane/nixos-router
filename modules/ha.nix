_:
let
  zigbee-dev-id = "/dev/serial/by-id/usb-ITead_Sonoff_Zigbee_3.0_USB_Dongle_Plus_a24db1dbf31bef11956aa3d94909ffd0-if00-port0";
  ble-dev-id = "/dev/ble-csr8510";
  ha-config-dir = "/var/lib/home-assistant";
  ma-config-dir = "/var/lib/music-assistant";
in
{
  flake.modules.nixos.ha = {
    # Enable bluetooth on host
    hardware.bluetooth.enable = true;

    # CSR8510 BLE dongle has no serial number, so give it a stable symlink
    services.udev.extraRules = ''
      SUBSYSTEM=="usb", ATTR{idVendor}=="0a12", ATTR{idProduct}=="0001", SYMLINK+="ble-csr8510"
    '';

    virtualisation.oci-containers = {
      backend = "podman";

      # Home Assistant container
      containers.homeassistant = {
        volumes = [
          "${ha-config-dir}:/config"
          "/run/dbus:/run/dbus:ro" # needed for bluetooth
        ];
        environment.TZ = "America/New_York";
        image = "ghcr.io/home-assistant/home-assistant:stable";
        extraOptions = [
          "--network=host"
          "--device=${zigbee-dev-id}:${zigbee-dev-id}"
          "--device=${ble-dev-id}:${ble-dev-id}"
          "--cap-add=NET_ADMIN"
          "--cap-add=NET_RAW"
        ];
      };

      # Music Assistant container
      containers.musicassistant = {
        image = "ghcr.io/music-assistant/server:stable";
        volumes = [ "${ma-config-dir}:/data" ];
        environment.TZ = "America/New_York";
        extraOptions = [ "--network=host" ];
      };
    };

    # Mosquitto MQTT broker
    services.mosquitto = {
      enable = true;
      listeners = [
        {
          port = 1883;
          users.mqtt = {
            acl = [ "readwrite #" ];
            hashedPassword = "$7$1000$OXz5xnmYq8HQK24g/6GigWWld+8HaqLuG3T9o4KBK5EJ4n7G80cjHnFJokE/98e0/MGhQv8mo6g6q/Kq2+oWmQ==$sBWt01XxlYyvNH6SMXPkkfVSV+lk581rjZiZ228pWrUoPVeuWc9ZdmijioZ1pspTwKoMEWQy/49ADvz81QgFAw==";
          };
        }
      ];
    };

    # Persisted directories
    persistence.extraDirectories = [
      ha-config-dir
      "/var/lib/bluetooth"
      ma-config-dir
    ];
  };
}
