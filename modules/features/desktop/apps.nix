{ ... }:
let
  appsModule =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        spotify
        obsidian
        bitwarden-desktop
      ];
    };
in
{
  flake.nixosModules.apps = {
    imports = [ appsModule ];
    programs.firefox.enable = true;
  };
  flake.darwinModules.apps = {
    imports = [ appsModule ];
    # Install Firefox through Homebrew on MacOS
    homebrew = {
      enable = true;
      casks = [ "firefox" ];
    };
  };
}
