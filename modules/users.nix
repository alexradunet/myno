# User accounts.
{ ... }:
{
  nixos.modules.host = { pkgs, ... }: {
    users.users.alex = {
      isNormalUser = true;
      description = "alex";
      extraGroups = [ "networkmanager" "wheel" ];
      packages = [
        pkgs.git
        pkgs.gh
      ];
    };
  };
}
