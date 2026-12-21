# Alex's shared workspace. /myno/memory is a real directory, not a symlink:
# programs.barec.memoryDir (modules/barec.nix) points Barec at it, and it
# synchronizes as its own Syncthing folder (modules/barec-sync.nix).
{ ... }:
{
  nixos.modules.common = {
    systemd.tmpfiles.rules = [
      "d /myno 0755 alex users - -"
      "d /myno/repos 0755 alex users - -"
      "d /myno/wiki 0755 alex users - -"
      "d /myno/memory 0755 alex users - -"
    ];
  };
}
