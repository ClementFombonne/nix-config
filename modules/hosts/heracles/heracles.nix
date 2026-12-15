{ self, inputs, ... }:
{
  flake.nixosModules.heraclesConfiguration =
    { pkgs, ... }:
    {
      imports = [
        self.nixosModules.monitors
        self.nixosModules.heraclesHardware
      ];
      home-manager.users.clement = self.homeModules.heraclesHome;

      networking = {
        hostName = "heracles";
      };
      system.stateVersion = "26.11";
      hardware.monitors = [
        {
          name = "DP-2";
          width = 1920;
          height = 1080;
          refreshRate = 143.85;
          x = 0;
          y = 0;
          scale = 1.0;
          transform = 1;
          workspaces = [
            6
            7
            8
            9
          ];
        }
        {
          name = "DP-3";
          width = 2560;
          height = 1440;
          refreshRate = 165.00;
          x = 1080;
          y = 0;
          scale = 1.0;
          primary = true;
          workspaces = [
            1
            2
            3
            4
            5
          ];
        }
      ];
    };
}
