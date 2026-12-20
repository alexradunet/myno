# Terminal multiplexer.
{ ... }:
{
  nixos.modules.host = {
    programs.tmux.enable = true;
  };
}
