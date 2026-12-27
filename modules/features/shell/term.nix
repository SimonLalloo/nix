{ ... }:
let
  termModule =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        gh
        claude-code
        poppler-utils # Used by Claude to read PDFs

        ripgrep
        fzf
      ];
    };
in
{
  flake.nixosModules.term = termModule;
  flake.darwinModules.term = termModule;
}
