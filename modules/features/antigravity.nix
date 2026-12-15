{ self, ... }:
{
  flake.nixosModules.antigravity =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        antigravity-ide
        antigravity-cli
      ];
    };
}
