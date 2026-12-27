{ ... }:
{
  flake.nixosModules.wmUtils =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        thunar # File manager
        pdfpc # PDF viewer for presendations, etc.
        dunst # Notifications
      ];
    };
}
