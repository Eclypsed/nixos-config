{
  self,
  ...
}:
let
  username = "eclypse";
in
{
  flake.modules.nixos.${username} =
    { config, ... }:
    {
      imports = with self.modules.nixos; [
        home-manager
        zsh
      ];

      users.users.${username} = {
        isNormalUser = true;
        uid = 1000;
        description = "Eclypse";
        extraGroups = [
          "networkmanager"
          "wheel"
          "scanner"
          "lp"
          "dialout"
        ];
        hashedPasswordFile = config.age.secrets.eclypse-password.path;
        shell = config.programs.zsh.package;
      };

      age.secrets.eclypse-password.rekeyFile = "${self}/secrets/originals/eclypse-password.age";

      home-manager.users.${username} = {
        imports = [ self.modules.homeManager.${username} ];
        # Home is created along with the host, so they share a state version
        home.stateVersion = config.system.stateVersion;
      };
    };

  flake.modules.homeManager.${username} =
    { lib, ... }:
    let
      profiles = "${self}/assets/profiles";
      matches =
        builtins.readDir profiles |> builtins.attrNames |> builtins.filter (lib.hasPrefix "${username}.");
      profilePicture =
        if builtins.length matches == 1 then
          builtins.head matches
        else
          throw "Expected exactly one ${username}.* file in ${toString profiles}, found: [${toString matches}]";
    in
    {
      home = {
        inherit username;
        homeDirectory = "/home/${username}";

        file = {
          ".face".source = "${profiles}/${profilePicture}";
        };
      };

      programs.home-manager.enable = true;
    };
}
