{ ... }:
{
  flake.nixosModules.syncthing = {
    services.syncthing = {
      enable = true;
      user = "simon";
      dataDir = "/home/simon";
      configDir = "/home/simon/.config/syncthing";
    };
  };
}
