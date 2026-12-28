{
  flake.modules.homeManager.git =
    {
      lib,
      pkgs,
      config,
      ...
    }:
    let
      name = "Eclypsed";
      email = "Ec1ypsed@proton.me";
      # Every YubiKey's SSH key, so commits signed by any of them verify (see docs/src/keys/yubikeys.md)
      signers = [
        "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIJEOaAbdro59xeJMzGjcPwHMUB3gFpSoBsdcRbJgcJPYAAAACXNzaDphbHBoYQ== ssh:alpha"
        "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAID7u5OXI+s+LBqN0gdYp0B3Tgoy8JLRFtXoTyFJaAJLoAAAACHNzaDpiZXRh ssh:beta"
        # alpha's key from before the naming scheme. It stays after being deleted from the YubiKey,
        # so the commits it signed still verify; without its private half, it can't sign new ones.
        "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIB2h6y1Al2OVotYIpwPZMjiBLAncAI2pAPgES2+gVbJqAAAABHNzaDo= ssh:"
      ];
    in
    {
      home.packages = with pkgs; [ git-ignore ];

      programs = {
        git = {
          enable = true;
          settings = {
            user = {
              inherit name email;
              # The daily YubiKey's. If it's lost, switch to another's until its replacement is set up.
              signingKey = "${config.home.homeDirectory}/.ssh/id_ed25519_sk_rk_alpha.pub";
            };
            init = {
              defaultBranch = "main";
            };
            pull = {
              rebase = true;
            };
          };
          signing = {
            format = "ssh";
            signByDefault = true;
            allowedSigners = lib.concatMapStrings (key: ''
              ${email} namespaces="git" ${key}
            '') signers;
          };
        };
        lazygit = {
          enable = true;
          enableZshIntegration = true;
          shellWrapperName = "lg";
        };
        gh = {
          enable = true;
          hosts = {
            "github.com" = {
              user = name;
            };
          };
          settings = {
            git_protocol = "ssh";
            prompt = "enabled";
            prefer_editor_prompt = "enabled";
            pager = "${config.programs.bat.package}";
            aliases = {
              co = "pr checkout";
            };
            color_labes = "enabled";
            accessible_colors = "disabled";
            accessible_prompter = "disabled";
            spinner = "enabled";
            telemetry = "disabled";
          };
        };
        # gh-dash?
      };
    };
}
