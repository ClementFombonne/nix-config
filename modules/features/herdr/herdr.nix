{ self, ... }: {
  flake.nixosModules.herdr = { pkgs, ... }: {

    environment.systemPackages = [
      pkgs.herdr
    ];

    home-manager.users.clement.imports = [ self.homeModules.herdr ];
  };

  flake.homeModules.herdr = { pkgs, ... }: {
  };
}
