_: {
  flake.modules.nixos.restic = { config, pkgs, ... }: {
    age.secrets.restic-password = {
      rekeyFile = ../secrets/restic-password.age;
      owner = "root";
      group = "root";
      mode = "0400";
    };

    age.secrets.restic-env = {
      rekeyFile = ../secrets/restic-env.age;
      owner = "root";
      group = "root";
      mode = "0400";
    };

    services.restic.backups.router = {
      user = "root";
      repository = "s3:https://e9781a10f02e63485e6dca2fffe03e66.r2.cloudflarestorage.com/nixos-router-persist";
      passwordFile = config.age.secrets.restic-password.path;
      environmentFile = config.age.secrets.restic-env.path;
      initialize = true;
      # Back up an atomic read-only snapshot of /persist so the live
      # SQLite/MongoDB dirs are captured consistently.
      paths = [ "/restic-snapshot" ];
      backupPrepareCommand = ''
        ${pkgs.btrfs-progs}/bin/btrfs subvolume delete /restic-snapshot 2>/dev/null || true
        ${pkgs.btrfs-progs}/bin/btrfs subvolume snapshot -r /persist /restic-snapshot
      '';
      backupCleanupCommand = ''
        ${pkgs.btrfs-progs}/bin/btrfs subvolume delete /restic-snapshot 2>/dev/null || true
      '';
      timerConfig = {
        OnCalendar = "daily";
        Persistent = true;
      };
      pruneOpts = [
        "--keep-daily 7"
        "--keep-weekly 5"
        "--keep-monthly 12"
      ];
      runCheck = true;
      checkOpts = [ "--read-data-subset=5%" ];
    };
  };
}
