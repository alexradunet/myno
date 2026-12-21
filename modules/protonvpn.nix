# Proton VPN desktop client for zmeu.
# Package renamed from protonvpn-gui to proton-vpn in nixpkgs.
{ ... }:
{
  nixos.modules.zmeu = { pkgs, ... }: {
    users.users.alex.packages = [ pkgs.proton-vpn ];
  };
}
