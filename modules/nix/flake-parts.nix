{
  inputs,
  lib,
  ...
}:
{
  imports = [
    inputs.flake-parts.flakeModules.modules
  ];

  config = {
    systems = [
      "aarch64-darwin"
      "aarch64-linux"
      "x86_64-darwin"
      "x86_64-linux"
    ];

    # `nix develop`: the tools for managing this flake, contributed by the features that use them
    perSystem =
      { config, pkgs, ... }:
      {
        options = {
          devShellPackages = lib.mkOption {
            type = lib.types.listOf lib.types.package;
            default = [ ];
          };
          devShellEnv = lib.mkOption {
            type = lib.types.attrsOf lib.types.str;
            default = { };
          };
        };

        config.devShells.default = pkgs.mkShell {
          packages = config.devShellPackages;
          env = config.devShellEnv;
        };
      };
  };

  # Enables the *Factory Aspect*
  options.flake.factory = lib.mkOption {
    type = lib.types.attrsOf lib.types.unspecified;
    default = { };
  };
}
