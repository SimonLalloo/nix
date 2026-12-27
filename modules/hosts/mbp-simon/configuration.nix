{ self, ... }:
{
  flake.darwinModules.mbpSimonConfiguration =
    { lib, ... }:
    {
      imports = [
        self.darwinModules.nixSettings

        self.darwinModules.term
        self.darwinModules.direnv

        self.darwinModules.zsh
        self.darwinModules.tmux

        self.darwinModules.neovim
        self.darwinModules.development
        self.darwinModules.git
        self.darwinModules.apps
        self.darwinModules.work
      ];

      nixpkgs.hostPlatform = "aarch64-darwin";

      shells.zsh.enable = true;
      # The wrapped zsh doesn't read ~/.zprofile or ~/.zshrc, so PATH is set up here
      homebrew.enableZshIntegration = true;
      environment.systemPath = lib.mkBefore [ "$HOME/.local/bin" ];
      term.tmux.enable = true;

      environment.shellAliases.rebuild = "sudo darwin-rebuild switch --flake ~/nix#mbp-simon";

      users.users.simon = {
        name = "simon";
        home = "/Users/simon";
      };

      networking.hostName = "mbp-simon";
      system.primaryUser = "simon";
      system.stateVersion = 5;
    };
}
