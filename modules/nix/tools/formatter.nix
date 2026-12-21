{
  # `nix fmt` formats every .nix file in the repo with nixfmt (through treefmt). nixfmt itself is in
  # `nix develop` for formatting single files.
  perSystem =
    { pkgs, ... }:
    {
      formatter = pkgs.nixfmt-tree;
      devShellPackages = [ pkgs.nixfmt ];
    };
}
