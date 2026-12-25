{
  self,
  ...
}:
{
  # The terminal environment every host gets. Import this rather than its parts: aspects aren't
  # deduplicated, so importing one of these again elsewhere would evaluate it twice.
  flake.modules.homeManager.cli = { pkgs, ... }: {
    imports = with self.modules.homeManager; [
      ai-coding
      bat
      btop
      devenv
      eza
      fastfetch
      fzf
      git
      helix
      ssh
      starship
      xdg
      yazi
      zellij
      zoxide
      zsh
    ];

    home.packages = with pkgs; [
      disktui
      speedtest-go
      caligula
    ];
  };
}
