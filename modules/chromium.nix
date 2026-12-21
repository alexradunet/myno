# Chromium browser for zmeu, replacing epiphany (GNOME Web).
# Extensions are force-installed via Chromium enterprise policy
# (ExtensionInstallForcelist), so they appear pre-installed and cannot
# be removed from the browser UI.
#
# Extension IDs (from the Chrome Web Store URL):
#   cjpalhdlnbpafiamejdnhcphjbkeiagm  uBlock Origin
#   ghmbeldphafepmbegfdlkpapadhbakde  Proton Pass
{ ... }:
{
  nixos.modules.zmeu = { ... }: {
    programs.chromium = {
      enable = true;
      extensions = [
        "cjpalhdlnbpafiamejdnhcphjbkeiagm" # uBlock Origin
        "ghmbeldphafepmbegfdlkpapadhbakde" # Proton Pass
      ];
    };
  };
}
