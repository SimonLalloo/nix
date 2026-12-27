{ inputs, ... }:
let
  termModule =
    { pkgs, ... }:
    {
      # Weekly prebuilt index for comma (`, <cmd>`), so there is no local indexing
      programs.nix-index-database.comma.enable = true;

      environment.systemPackages = with pkgs; [
        gh
        claude-code
        poppler-utils # Used by Claude to read PDFs

        ripgrep
        fzf
        nh
      ];
    };
in
{
  flake.nixosModules.term = {
    imports = [
      termModule
      inputs.nix-index-database.nixosModules.nix-index
    ];
  };
  flake.darwinModules.term = {
    imports = [
      termModule
      inputs.nix-index-database.darwinModules.nix-index
    ];
  };
}
