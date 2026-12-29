{
  flake.modules.homeManager.ssh = { config, ... }: {
    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings = {
        "*" = {
          # Every YubiKey's SSH key: whichever is plugged in signs
          IdentityFile = map (name: "${config.home.homeDirectory}/.ssh/${name}") [
            "id_ed25519_sk_rk_alpha"
            "id_ed25519_sk_rk_beta"
          ];
        };
      };
    };
  };
}
