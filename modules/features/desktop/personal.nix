{ ... }:
let
  personalModule =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        discord
      ];
    };
in
{
  flake.nixosModules.personal = personalModule;
  flake.darwinModules.personal = personalModule;
}
