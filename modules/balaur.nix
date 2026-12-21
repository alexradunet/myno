# balaur's identity: the headless server (Ryzen AI 9 HX 370, Radeon 890M).
{ ... }:
{
  nixos.modules.balaur = {
    networking.hostName = "balaur";
    system.stateVersion = "26.11";
  };
}
