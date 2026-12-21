{
  # Values more than one feature needs. A generic module, so the same options exist in NixOS
  # (system-base imports it) and Home Manager (the home-manager tool imports it and copies the
  # system's values in). Each value is an option default, so a host changes one by setting it, e.g.
  # `constants.username = "someone";`, and the change reaches its Home Manager users too.
  flake.modules.generic.constants =
    { lib, pkgs, ... }:
    let
      inherit (lib) mkOption types;
    in
    {
      options.constants = {
        username = mkOption {
          type = types.str;
          default = "eclypse";
          description = "The main user: tailscale operator, WSL default user, owner of the network shares.";
        };

        eclypsecloud = {
          hostname = mkOption {
            type = types.str;
            default = "eclypsecloud";
            description = "The home server's Tailscale machine name, resolved by MagicDNS.";
          };
          homepagePort = mkOption {
            type = types.port;
            default = 30054;
            description = "Port of the home server's dashboard, used as the browser homepage.";
          };
        };

        fonts = {
          sansSerif = mkOption {
            type = types.str;
            default = "Noto Sans";
          };
          monospace = mkOption {
            type = types.str;
            default = "Maple Mono";
          };
        };

        cursor = {
          name = mkOption {
            type = types.str;
            default = "catppuccin-mocha-dark-cursors";
          };
          package = mkOption {
            type = types.package;
            default = pkgs.catppuccin-cursors.mochaDark;
            defaultText = lib.literalExpression "pkgs.catppuccin-cursors.mochaDark";
          };
          size = mkOption {
            type = types.int;
            default = 16;
          };
        };
      };
    };
}
