{
  flake.modules.nixos.netbox = { pkgs, ... }: {
    services.netbox = {
      enable = true;
      package = pkgs.netbox_4_7;
      bind = "127.0.0.1:8000";
    };

    services.postgresqlBackup = {
      enable = true;
      databases = [ "netbox" ];
      location = "/var/backup/postgresql";
      compression = "zstd";
      compressionLevel = 10;
      startAt = "*-*-* 01:15:00";
    };

    # Allow nginx to read NetBox's static files
    users.users.nginx.extraGroups = [ "netbox" ];

    persistence.extraDirectories = [
      "/var/lib/netbox"
      "/var/lib/postgresql"
      "/var/lib/redis-netbox"
      "/var/backup/postgresql"
    ];
  };
}
