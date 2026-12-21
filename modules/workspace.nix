# Alex's shared workspace. Keep the real Barec memory in its Syncthing folder;
# /myno/memory is only a convenient view, so synchronization keeps working.
{ ... }:
{
  nixos.modules.common = {
    systemd.tmpfiles.rules = [
      "d /myno 0755 alex users - -"
      "d /myno/repos 0755 alex users - -"
      "d /myno/wiki 0755 alex users - -"
      "L+ /myno/memory - - - - /home/alex/.config/barec/memory"
    ];
  };
}
