{ ... }:
let
  workModule =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        slack
        zoom-us
      ];
    };
in
{
  flake.nixosModules.work = workModule;
  flake.darwinModules.work =
    { pkgs, ... }:
    {
      imports = [ workModule ];
      environment.systemPackages = with pkgs; [
        linear
      ];
    };
}
