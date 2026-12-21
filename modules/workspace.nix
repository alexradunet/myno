# Alex's shared workspace. Memory and global instructions are real directories,
# not symlinks: programs.barec (modules/barec.nix) points Barec at them, and
# modules/barec-sync.nix synchronizes each as its own Syncthing folder.
{ ... }:
{
  nixos.modules.common = {
    systemd.tmpfiles.rules = [
      "d /myno 0755 alex users - -"
      "d /myno/repos 0755 alex users - -"
      "d /myno/wiki 0755 alex users - -"
      "d /myno/memory 0755 alex users - -"
      "d /myno/agents 0755 alex users - -"
    ];
  };
}
