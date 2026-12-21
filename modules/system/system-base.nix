{
  self,
  ...
}:
{
  flake.modules.nixos.system-base =
    { pkgs, ... }:
    {
      imports = [
        self.modules.generic.constants
        # Flake infrastructure every host needs (modules/nix/)
        self.modules.nixos.nix-settings
        self.modules.nixos.secrets
      ];

      environment = {
        systemPackages = with pkgs; [
          vim
          git
          disktui
          speedtest-go
        ];
        variables = {
          EDITOR = "vim";
        };
      };

      programs.nix-ld.enable = true;

      # Set your time zone.
      time.timeZone = "America/New_York";

      # Select internationalisation properties.
      i18n = {
        defaultLocale = "en_US.UTF-8";
        extraLocaleSettings = {
          LC_ADDRESS = "en_US.UTF-8";
          LC_IDENTIFICATION = "en_US.UTF-8";
          LC_MEASUREMENT = "en_US.UTF-8";
          LC_MONETARY = "en_US.UTF-8";
          LC_NAME = "en_US.UTF-8";
          LC_NUMERIC = "en_US.UTF-8";
          LC_PAPER = "en_US.UTF-8";
          LC_TELEPHONE = "en_US.UTF-8";
          LC_TIME = "en_US.UTF-8";
        };
      };

      users.mutableUsers = false;
    };
}
