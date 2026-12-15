{ self, ... }:
{
  flake.nixosModules.profile-local-ai =
    { ... }:
    {
      imports = with self.nixosModules; [
        ollama
        hermes-agent
      ];
    };
}
