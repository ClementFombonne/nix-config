{ self, inputs, ... }:
{
  flake.nixosModules.hermes-agent =
    { ... }:
    {
      home-manager.users.clement.imports = [ self.homeModules.hermes-agent ];
    };

  flake.homeModules.hermes-agent =
    { ... }:
    {
      imports = [
        inputs.hermes-agent.homeManagerModules.default
      ];

      programs.hermes-agent = {
        enable = true;
        desktop.enable = true;
      };
    };
}
