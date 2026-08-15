{ self, inputs, ... }: {
  flake.nixosConfigurations.orion = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      baseHomeManager
      orionConfiguration
      profile-desktop
      profile-development
      intel-cpu
      intel-gpu
      nix-ld

      steam
      obsidian
      onlyoffice
      discord
      media-utils
    ];
  };
}
