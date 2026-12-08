{
  self,
  inputs,
  ...
}:
{
  flake.nixosConfigurations.vanta = inputs.nixpkgs.lib.nixosSystem {
    modules = [ self.modules.nixos.vanta ];
  };

  flake.modules.nixos.vanta =
    { pkgs, ... }:
    {
      imports = with self.modules.nixos; [
        intel
        system-base
        agenix
        bluetooth
        boot
        eclypsecloud-shares
        firmware
        fprintd
        niri
        noctalia
        pipewire
        power-management
        printing
        tailscale
        yubikey

        # Users
        eclypse
      ];

      home-manager.users.eclypse = {
        imports =
          with self.modules.homeManager;
          [
            ai-coding
            bat
            btop
            cd-audio-tools
            devenv
            eza
            fastfetch
            firefox
            fonts
            foot
            fzf
            helix
            ssh
            starship
            styling
            vesktop
            vicinae
            xdg
            yazi
            zed
            zellij
            zen-browser
            zoxide
            zsh
          ]
          ++ (with self.factory.homeManager; [
            (git {
              name = "Eclypsed";
              email = "Ec1ypsed@proton.me";
              signingKey = "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIB2h6y1Al2OVotYIpwPZMjiBLAncAI2pAPgES2+gVbJqAAAABHNzaDo= ssh:";
            })
          ]);
        home.packages = with pkgs; [
          obsidian
          trayscale
          teams-for-linux
          vlc

          # Image viewer - use one of these
          qimgv
          # gthumb
          # kdePackages.gwenview
        ];
      };

      # programs.gdk-pixbuf.modulePackages = [ pkgs.librsvg ]; # Enable this in a module that needs it

      # The Logitech keyboard's receiver (046d:c547) signals a remote wakeup seconds into every
      # suspend, so the laptop would never stay asleep. The mouse receiver can still wake it.
      services.udev.extraRules = ''
        ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="046d", ATTR{idProduct}=="c547", ATTR{power/wakeup}="disabled"
      '';

      services.openssh.generateHostKeys = true;
      hostPubkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAaDVBJdMDFL8r9NQCbaLe+DPHGhGzRv2N7+7m1/U8DP";

      networking.hostName = "vanta";
      networking.networkmanager.enable = true;

      # This option defines the first version of NixOS you have installed on this particular machine,
      # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
      #
      # Most users should NEVER change this value after the initial install, for any reason,
      # even if you've upgraded your system to a new NixOS release.
      #
      # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
      # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
      # to actually do that.
      #
      # This value being lower than the current NixOS release does NOT mean your system is
      # out of date, out of support, or vulnerable.
      #
      # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
      # and migrated your data accordingly.
      #
      # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
      system.stateVersion = "25.05"; # Did you read the comment?
    };
}
