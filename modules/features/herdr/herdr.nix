{ self, inputs, ... }: {
  flake.nixosModules.herdr = { pkgs, ... }: {

    environment.systemPackages = [
      inputs.herdr.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];

    home-manager.users.clement.imports = [ self.homeModules.herdr ];
  };

  flake.homeModules.herdr = { pkgs, ... }: {
  };
}
