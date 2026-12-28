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
        "stu" = {
          Hostname = "stu.cs.jmu.edu";
          User = "tamassno";
          LocalForward = [
            {
              bind.port = 5432;
              host = {
                address = "data.cs.jmu.edu";
                port = 5432;
              };
            }
          ];
          ServerAliveCountMax = 5;
          ServerAliveInterval = 60;
        };
        "cluster" = {
          Hostname = "login02.cluster.cs.jmu.edu";
          User = "tamassno";
          ProxyJump = "stu";
        };
      };
    };
  };
}
