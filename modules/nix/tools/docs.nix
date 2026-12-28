{ self, ... }:
{
  # docs/ is an mdBook. `nix build .#docs` renders it to ./result; inside `nix develop`,
  # `mdbook serve docs` serves it locally and rebuilds on every edit.
  perSystem =
    { pkgs, ... }:
    {
      devShellPackages = [ pkgs.mdbook ];

      # builtins.path copies just docs/ into the store, so the book only rebuilds when it changes.
      # "${self}/docs" alone would make it depend on the whole repo.
      packages.docs = pkgs.runCommand "docs" { nativeBuildInputs = [ pkgs.mdbook ]; } ''
        mdbook build ${builtins.path { path = "${self}/docs"; }} --dest-dir "$out"
      '';
    };
}
