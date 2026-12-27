{ ... }:
{
  flake.nixosModules.photos =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        nomacs
        digikam
        darktable
        focus-stack
        libraw
        gphoto2
      ];
    };
}
