# Gaming on zmeu: Lutris for Battle.net and World of Warcraft.
# Current Lutris uses Proton through umu by default; 32-bit Mesa supports
# older Battle.net components and Wine dependencies.
{ ... }:
{
  nixos.modules.zmeu = { pkgs, ... }: {
    hardware.graphics.enable32Bit = true;

    programs.gamemode.enable = true;

    users.users.alex.packages = with pkgs; [
      gamemode
      lutris
      umu-launcher
      wine
      winetricks
    ];
  };
}
