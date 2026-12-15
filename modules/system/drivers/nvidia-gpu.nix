{ self, ... }: {
  flake.nixosModules.nvidia-gpu = { pkgs, config, ... }: {
    environment.systemPackages = with pkgs; [
      nvtop
      vulkan-tools
    ];
    services.xserver.videoDrivers = [ "nvidia" ];

    hardware.graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = with pkgs; [
        nvidia-vaapi-driver
      ];
    };

    environment.sessionVariables = {
      LIBVA_DRIVER_NAME = "nvidia";
    };

    hardware.nvidia = {
      modesetting.enable = true;

      powerManagement.enable = true;
      powerManagement.finegrained = false;

      open = true;

      nvidiaSettings = true;
      nvidiaPersistenced = true;

      moduleParams.nvidia = {
        NVreg_UsePageAttributeTable = 1;
      };

      package = config.boot.kernelPackages.nvidiaPackages.stable;
    };
  };
}
