{ self, ... }: {
  flake.nixosModules.profile-desktop = { ... }: {
    imports = with self.nixosModules; [
      core
      audio
      bluetooth
      network
      hyprland
      ghostty
      zen-browser
      media-utils
      proton-tools
      signal
      desktop-theme
    ];
  };
}
