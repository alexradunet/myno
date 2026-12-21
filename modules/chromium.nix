# Chromium browser for zmeu, replacing epiphany (GNOME Web).
#
# programs.chromium.enable only wires up enterprise policies (extension
# force-install, etc.) — it does NOT install the browser package itself.
# The package goes into the user's profile like other apps.
#
# Extensions are force-installed via Chromium enterprise policy
# (ExtensionInstallForcelist), so they appear pre-installed and cannot
# be removed from the browser UI.
#
# Extension IDs (from the Chrome Web Store URL):
#   cjpalhdlnbpafiamejdnhcphjbkeiagm  uBlock Origin
#   ghmbeldphafepmbegfdlkpapadhbakde  Proton Pass
{ ... }:
{
  nixos.modules.zmeu = { pkgs, ... }: {
    programs.chromium = {
      enable = true;
      extensions = [
        "cjpalhdlnbpafiamejdnhcphjbkeiagm" # uBlock Origin
        "ghmbeldphafepmbegfdlkpapadhbakde" # Proton Pass
      ];
    };

    users.users.alex.packages = [ pkgs.chromium ];
  };
}
