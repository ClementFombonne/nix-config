{ self, inputs, ... }:
{
  flake.nixosConfigurations.heracles = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      baseHomeManager
      heraclesConfiguration
      profile-desktop
      profile-development
      profile-local-ai
      plasma
      amd-cpu
      nvidia-gpu
      nix-ld

      steam
      obsidian
      onlyoffice
      discord
      media-utils
    ];
  };
}
