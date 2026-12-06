# Weekly cleanup: delete system/user generations older than 14 days (always
# keeping the 5 newest), then garbage-collect the Nix store.
# Log: /var/log/nh-clean.log
{ pkgs, ... }:
{
  launchd.daemons.nh-clean = {
    command = "${pkgs.nh}/bin/nh clean all --keep-since 14d --keep 5";
    serviceConfig = {
      StartCalendarInterval = [
        {
          Weekday = 0; # Sunday
          Hour = 13;
          Minute = 7;
        }
      ];
      StandardOutPath = "/var/log/nh-clean.log";
      StandardErrorPath = "/var/log/nh-clean.log";
      EnvironmentVariables.PATH = "/nix/var/nix/profiles/default/bin:/usr/bin:/bin:/usr/sbin:/sbin";
    };
  };
}
