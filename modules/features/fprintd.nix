{
  flake.modules.nixos.fprintd =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      pam_exec = "${config.security.pam.package}/lib/security/pam_exec.so";

      # Exits 0 if any lid switch reports closed. Machines without a lid have no state file and always
      # fall through to the fingerprint prompt.
      lidClosed = pkgs.writeShellScript "lid-closed" ''
        for state in /proc/acpi/button/lid/*/state; do
          [[ -r $state ]] || continue
          read -r _ status < "$state"
          [[ $status == closed ]] && exit 0
        done
        exit 1
      '';
    in
    {
      # With the lid shut (docked) the sensor can't be reached, but pam_fprintd still prompts first.
      # Ctrl+C only falls through to the password prompt when sudo itself is in the foreground; when a
      # program spawns sudo mid-run (nixos-rebuild --sudo, caligula) the SIGINT kills the whole job.
      # Extend every PAM service so that, wherever pam_fprintd is in the stack, a lid check right
      # before it jumps over it while the lid is closed.
      options.security.pam.services = lib.mkOption {
        type = lib.types.attrsOf (
          lib.types.submodule (
            { config, ... }:
            let
              # Services without the default rule stack (e.g. `other`) have no fprintd rule at all.
              fprintd =
                config.rules.auth.fprintd or {
                  enable = false;
                  order = 0;
                };
            in
            {
              config.rules.auth.fprintd-skip-lid-closed = {
                inherit (fprintd) enable;
                order = fprintd.order - 1;
                control = "[success=1 default=ignore]";
                modulePath = pam_exec;
                args = [
                  "quiet"
                  "${lidClosed}"
                ];
              };
            }
          )
        );
      };

      config = {
        services.fprintd.enable = true;

        # Fixes some issue with greeters and lock screens hanging.
        # Noctalia's lock screen authenticates against the `login` PAM service and
        # drives the fingerprint reader itself over D-Bus, so pam_fprintd must be
        # stripped from that stack or the two fight for the sensor.
        security.pam.services = {
          greetd.fprintAuth = false;
          login.fprintAuth = false;
          su.fprintAuth = false;
        };
      };
    };
}
