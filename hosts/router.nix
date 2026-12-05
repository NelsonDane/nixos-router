{ inputs, config, ... }: {
  flake.nixosConfigurations.router = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    specialArgs = { inherit inputs; };
    modules = [
      # Hardware
      config.flake.modules.nixos.hardware
      # Modules
      config.flake.modules.nixos.age
      config.flake.modules.nixos.base
      config.flake.modules.nixos.dhcp
      config.flake.modules.nixos.disko
      config.flake.modules.nixos.dns
      config.flake.modules.nixos.firewall
      config.flake.modules.nixos.ha
      config.flake.modules.nixos.impermanence
      config.flake.modules.nixos.mdns
      config.flake.modules.nixos.netbox
      config.flake.modules.nixos.nginx
      config.flake.modules.nixos.nics
      config.flake.modules.nixos.restic
      config.flake.modules.nixos.unifi
      config.flake.modules.nixos.users
      config.flake.modules.nixos.wg

      {
        networking.hostName = "router";
        system.stateVersion = "26.05";

        age.hostPubkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMIMpzboj1AamRyT58z4YS5w0CDhDrTW87umak/nU5yo";
      }
    ];
  };
}
