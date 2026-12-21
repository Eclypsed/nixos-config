{
  self,
  ...
}:
{
  # How Nix itself behaves on a host: daemon settings, binary caches, and the nixpkgs instance the
  # system is built from. Every host gets this through system-base.
  flake.modules.nixos.nix-settings = {
    nix = {
      # No nix-path: NixOS already sets NIX_PATH to nixpkgs=flake:nixpkgs, and the nixpkgs registry
      # entry it resolves through points at this flake's pinned nixpkgs.
      settings = {
        experimental-features = [
          "nix-command"
          "flakes"
          "pipe-operators"
        ];
        extra-substituters = [
          "https://cache.nixos.org"
          "https://nix-community.cachix.org"
          "https://devenv.cachix.org"
          "https://vicinae.cachix.org"
          "https://noctalia.cachix.org"
          "https://cache.numtide.com"
        ];
        extra-trusted-public-keys = [
          "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
          "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
          "vicinae.cachix.org-1:1kDrfienkGHPYbkpNj1mWTr7Fm1+zcenzgTizIcI3oc="
          "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
          "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
        ];
      };
    };

    nixpkgs = {
      config = {
        allowUnfree = true;
      };
      overlays = [
        self.overlays.default # This flake's packages (modules/nix/packages.nix)
      ];
    };
  };
}
