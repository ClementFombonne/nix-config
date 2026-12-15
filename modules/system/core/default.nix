{ self, ... }: {
  flake.nixosModules.core = { pkgs, ... }: {
    imports = [
      self.nixosModules.core-boot
      self.nixosModules.core-nix
      self.nixosModules.core-user
      self.nixosModules.core-locale
    ];
    environment.defaultPackages = [ ];

    services = {
      power-profiles-daemon.enable = true;
      upower.enable = true;
      openssh = {
        enable = true;
        settings = {
          PermitRootLogin = "no";
          PasswordAuthentication = false; # Best practice: enforce SSH keys
        };
      };

      avahi = {
        enable = true;
        nssmdns4 = true;
        settings.publish = {
          disable-publishing = false;
          publish-addresses = true;
          publish-workstation = true;
        };
      };

      gvfs.enable = true;
    };

    environment.systemPackages = with pkgs; [
      # core pacakges
      usbutils
      lsof
      acpi
      file
      # core tool
      vim
      zip
      unzip
      python3
    ];
    programs.git = {
      enable = true;
      config = {
        init = {
          defaultBranch = "main";
        };
        user.name = "Clément Fombonne";
        user.email = "clement.fombonne@proton.me";
      };
    };
  };
}
