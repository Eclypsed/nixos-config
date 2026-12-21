{
  flake.modules.homeManager.fonts =
    { config, pkgs, ... }:
    {
      home.packages = with pkgs; [
        # Maple Mono
        maple-mono.truetype
        maple-mono.NF-unhinted
        maple-mono.NF-CN-unhinted

        # JetBrains Mono
        nerd-fonts.jetbrains-mono

        # Noto
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-color-emoji
      ];

      # The packages above provide the fonts named in constants.fonts
      fonts.fontconfig = {
        enable = true;
        defaultFonts = {
          sansSerif = [ config.constants.fonts.sansSerif ];
          monospace = [
            config.constants.fonts.monospace
            "JetBrainsMono Nerd Font"
          ];
          emoji = [ "Noto Color Emoji" ];
        };
      };
    };
}
