# Graphics stack for the Radeon 890M iGPU (Ryzen AI 9 HX 370, gfx1103,
# PCI 1002:150e). The amdgpu kernel driver already binds at boot (verified:
# /dev/dri/card1 exists, device/driver symlink points at amdgpu, firmware
# loads), so the kernel side needs nothing. What was missing is the
# userspace: Mesa DRI + Vulkan (RADV) drivers under /run/opengl-driver,
# which is what hardware.graphics.enable provides — without it, chromium's
# GPU process failed EGL init ("Failed to get system egl display") and
# MESA-LOADER found no dri_gbm.so.
# Versions: pinned nixpkgs ships mesa 26.3.2 (upstream latest stable is
# 26.3.1) and kernel 6.18 — both new enough for gfx1103.
# Deliberately not done: hardware.graphics.enable32Bit (no 32-bit apps or
# games on this machine) and early-initrd amdgpu loading (kmscon starts in
# stage 2, after udev has already bound the driver).
{ ... }:
{
  nixos.modules.host = { ... }: {
    hardware.graphics.enable = true;
  };
}
