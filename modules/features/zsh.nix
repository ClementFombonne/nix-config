{ self, ... }: {
  flake.nixosModules.zsh = { ... }: {
    programs.zsh.enable = true;
    imports = [ self.nixosModules.oh-my-posh ];

    home-manager.users.clement.imports = [ self.homeModules.zsh ];
  };

  flake.homeModules.zsh = { ... }: {
    programs.zsh = {
      enable = true;

      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;

      oh-my-zsh = {
        enable = true;
        theme = "fino";
        plugins = [
          "git"
          "sudo"
          "copyfile"
        ];
      };
    };
  };
}
