# SSH key-based auth between balaur and zmeu.
# Both public keys are authorized on both machines, so either can SSH
# into the other without a password. Private keys stay in ~/.ssh/ on
# each machine (generated manually, not managed by NixOS).
#
# Public keys (from ~/.ssh/id_ed25519.pub on each machine):
#   balaur: ssh-keygen -t ed25519 -C "alex@balaur"
#   zmeu:   ssh-keygen -t ed25519 -C "alex@zmeu"
{ ... }:
{
  nixos.modules.common = { ... }: {
    users.users.alex.openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOVMvevFB2tfXbgnFqAFCJTPacmvNrmnrtP4U2AahKlD alex@balaur"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMGFB6YUeMIrkll1JI6J1yTOxCFr9Nwp7VA2C6M7j+2k alex@zmeu"
    ];
  };
}
