# Alex's shared workspace: memory, instructions, and skills are real directories,
# not symlinks. programs.barec points Barec at them; barec-sync synchronizes each separately.
{ ... }:
{
  nixos.modules.common = {
    systemd.tmpfiles.rules = [
      "d /mynos 0755 alex users - -"
      "d /mynos/repos 0755 alex users - -"
      "d /mynos/wiki 0755 alex users - -"
      "d /mynos/memory 0755 alex users - -"
      "d /mynos/agents 0755 alex users - -"
      "d /mynos/skills 0755 alex users - -"
    ];
  };
}
