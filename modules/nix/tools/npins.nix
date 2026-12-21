{
  # Pins the non-flake sources in npins/ (e.g. the agent skills in ai-coding.nix). Hosts that want
  # npins for other projects add it to their own packages.
  perSystem =
    { pkgs, ... }:
    {
      devShellPackages = [ pkgs.npins ];
    };
}
