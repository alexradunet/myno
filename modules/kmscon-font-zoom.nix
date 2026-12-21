# Console font zoom toggle: prefix+Z in tmux (binding in ./tmux.conf) runs
# kmscon-font-toggle (./kmscon-font-toggle.sh), which injects
# Ctrl+Minus/Ctrl+Equal through ydotool's virtual keyboard. kmscon grabs
# those at the input layer, before tmux sees them, so the whole VT
# rescales between the configured 18px and the 4px floor of
# ./kmscon-zoom-floor.patch. Deliberately a keybinding, not a
# pane-focus hook: focus-following zoom would reflow the entire screen
# (this agent session included) on every focus change.
#
# ydotoold runs as root and creates the /dev/uinput virtual device;
# kmscon's udev monitor hotplugs input devices into already-running
# consoles (src/uterm/monitor.c watches the "input" subsystem), so no
# service ordering against kmsconvt@ is needed. The socket is group-
# writable for "users" (gid 100) so the client needs no root; on this
# single-user machine any local user could inject input anyway, which is
# the same trust level as the console itself.
{ ... }:
{
  nixos.modules.balaur = { pkgs, ... }: {
    # /dev/uinput for ydotoold; the node only exists once the module loads.
    boot.kernelModules = [ "uinput" ];

    environment.systemPackages = [
      pkgs.ydotool
      (pkgs.writeShellScriptBin "kmscon-font-toggle" (builtins.readFile ./kmscon-font-toggle.sh))
    ];

    systemd.services.ydotoold = {
      description = "ydotool daemon: virtual keyboard for kmscon font zoom injection";
      serviceConfig = {
        ExecStart = "${pkgs.ydotool}/bin/ydotoold --socket-path=/run/ydotool.sock --socket-perm=0660 --socket-own=0:100";
        Restart = "on-failure";
      };
      wantedBy = [ "multi-user.target" ];
    };
  };
}
