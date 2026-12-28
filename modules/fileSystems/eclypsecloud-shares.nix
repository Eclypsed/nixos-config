{
  self,
  ...
}:
{
  flake.modules.nixos.eclypsecloud-shares =
    {
      pkgs,
      config,
      ...
    }:
    let
      share =
        destination: resource:
        self.factory.nixos.cifs {
          inherit destination resource;
          host = config.constants.eclypsecloud.hostname;
          credentialsPath = config.age.secrets.eclypsecloud-eclypse.path;
          uid = config.users.users.${config.constants.username}.uid;
        };
    in
    {
      imports = [
        (share "/mnt/EclypseCloud" "EclypseCloud")
        (share "/mnt/Music" "music")
      ];

      age.secrets.eclypsecloud-eclypse.rekeyFile = "${self}/secrets/originals/eclypsecloud-eclypse.age";

      environment.systemPackages = with pkgs; [
        cifs-utils
      ];
    };
}
