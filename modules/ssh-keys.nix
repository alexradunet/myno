# SSH key-based auth for all devices.
# All public keys are authorized on both machines, so any device can
# SSH into either host without a password. Private keys stay in ~/.ssh/
# on each device (generated manually, not managed by NixOS).
#
# Public keys (from ~/.ssh/id_ed25519.pub on each device):
#   balaur: ssh-keygen -t ed25519 -C "alex@balaur"
#   zmeu:   ssh-keygen -t ed25519 -C "alex@zmeu"
#   phone:  ssh-keygen -t ed25519 -C "alex@phone" (Termux)
{ ... }:
{
  nixos.modules.common = { ... }: {
    users.users.alex.openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOVMvevFB2tfXbgnFqAFCJTPacmvNrmnrtP4U2AahKlD alex@balaur"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMGFB6YUeMIrkll1JI6J1yTOxCFr9Nwp7VA2C6M7j+2k alex@zmeu"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGnrj7mw+8+icxOb27v4V4vNEGhJQoclgl3n2q0b7xKj alex@phone"
    ];
  };
}
