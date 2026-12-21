# llama.cpp: the local inference server barec (this config's official agent,
# see modules/barec.nix) talks to — barec's README starts it as
#   llama-server -m <model>.gguf --jinja -c 131072 --port 8080
# Vulkan build (pkgs.llama-cpp-vulkan) so layers offload to the Radeon 890M
# iGPU: on this APU Vulkan roughly doubles tok/s over CPU-only, and with
# unified memory the model lives in system RAM either way. This needs the
# Mesa/RADV drivers that modules/graphics.nix provides
# (hardware.graphics.enable). kmscon keeps the display card; compute goes
# through the render node /dev/dri/renderD128, which is world-rw, so no group
# changes are needed. Layers left on the CPU still use Zen 5's AVX-512
# kernels via the package's default dynamic dispatch (GGML_CPU_ALL_VARIANTS).
#
# Version: pinned nixpkgs (2026-12-19) ships 1.0.0 (upstream tag v1.0.0,
# 2026-11-13); latest upstream stable is v1.2.0 (2026-12-16), which nixpkgs
# master already packages. This override ports master's bump onto our pin:
# version, src and npmDepsHash are copied from master's package.nix, plus the
# two changes that came with the bump — the web UI moved from tools/ui to
# ui/apps/chat (npmRoot) and test-mtmd-impl joined disabledTests.
# buildNumber/buildCommit are let-bindings in nixpkgs' package.nix rather than
# attrs, so they are patched into cmakeFlags and preConfigure here; they are
# purely informational (`llama-server --version`, /props, the web UI).
# Attributes that reference finalAttrs (npmDeps, preConfigure's pushd) follow
# the overrides automatically via mkDerivation's extensible recursion.
# Drop this override once the pinned nixpkgs revision includes 1.2.0.
#
# Vulkan on v1.2.0 needs one more fix, which nixpkgs master does not have
# either (its llama-cpp-vulkan 1.2.0 build fails the same way): upstream's
# Vulkan backend now compiles shaders through libshaderc built from source,
# and its vendored wrapper (ggml/src/ggml-vulkan/cmake/shaderc/) downloads
# the shaderc/glslang/SPIRV-Tools/SPIRV-Headers tarballs with FetchContent at
# configure time — impossible in the Nix sandbox. The wrapper's escape hatch
# is -DGGML_VULKAN_SHADERC_SOURCE_DIR pointing at a shaderc checkout populated
# with third_party deps (its utils/git-sync-deps layout); shadercTree below
# assembles exactly that from the same tarballs sources.json pins (same URLs,
# same sha256), so the build is offline and identical to upstream's fetch.
# python3 is added because the shaderc and SPIRV-Tools builds need it.
#
# Deliberately not done: no systemd service for llama-server (started by hand
# with whatever model is being tested) and no model downloaded by the config.
{ ... }:
{
  nixos.modules.balaur = { pkgs, ... }:
    let
      shadercTree = pkgs.runCommand "llama-cpp-vulkan-shaderc-tree" { } ''
        mkdir -p $out
        tar -xf ${pkgs.fetchurl {
          name = "shaderc-src";
          url = "https://codeload.github.com/google/shaderc/tar.gz/b64fd42c4a2a9d501c47aca5d3571f7673a5e9cc";
          hash = "sha256-sPc8L1DfXyTnj65tBPHpUTHGXqPqE/2JmKMXpdYypR8=";
        }} -C $out --strip-components=1
        mkdir -p $out/third_party/glslang $out/third_party/spirv-tools $out/third_party/spirv-headers
        tar -xf ${pkgs.fetchurl {
          name = "glslang-src";
          url = "https://codeload.github.com/KhronosGroup/glslang/tar.gz/e1b562a8bed273a02f30b59b66a5d499793cede5";
          hash = "sha256-kHF0okcTxiAsFG8WS/gXg/H7x5yMuCGjDxjxWeuYAxI=";
        }} -C $out/third_party/glslang --strip-components=1
        tar -xf ${pkgs.fetchurl {
          name = "spirv-tools-src";
          url = "https://codeload.github.com/KhronosGroup/SPIRV-Tools/tar.gz/ef96ed763b43b59b33b31b362f09a02b729fa1c9";
          hash = "sha256-gsYhRgg/1VhzWjFxz5fPxHkDyn02hILof5S9RIg8DwA=";
        }} -C $out/third_party/spirv-tools --strip-components=1
        tar -xf ${pkgs.fetchurl {
          name = "spirv-headers-src";
          url = "https://codeload.github.com/KhronosGroup/SPIRV-Headers/tar.gz/04fd3caa1e8267e4d95c806cad901181728e1006";
          hash = "sha256-OS9IAUCarZxPG3d0XxeZUv1iZOTIvQ/BvEXfpoB79tA=";
        }} -C $out/third_party/spirv-headers --strip-components=1
        # SPIRV-Tools also looks for its headers dep at external/spirv-headers
        # (its own git-sync-deps layout); cover both spellings.
        mkdir -p $out/third_party/spirv-tools/external/spirv-headers
        cp -r $out/third_party/spirv-headers/. $out/third_party/spirv-tools/external/spirv-headers/
      '';
    in
    {
      users.users.alex.packages = [
        (pkgs.llama-cpp-vulkan.overrideAttrs (finalAttrs: old: {
          version = "1.2.0";
          src = pkgs.fetchFromGitHub {
            owner = "ggml-org";
            repo = "llama.cpp";
            tag = "v1.2.0";
            hash = "sha256-lXTHl74vx6vzPJnHvajH0CCKd9y0rUM7KJZzZm7UmmM=";
          };
          npmRoot = "ui/apps/chat";
          npmDepsHash = "sha256-DTRhawes52okfj8z8F5fhrU7KeAOUoxyAcb1xaaRyiw=";
          nativeBuildInputs = old.nativeBuildInputs ++ [ pkgs.python3 ];
          cmakeFlags = (map (flag:
            if pkgs.lib.hasPrefix "-DLLAMA_BUILD_NUMBER:" flag then
              "-DLLAMA_BUILD_NUMBER:STRING=13368"
            else if pkgs.lib.hasPrefix "-DLLAMA_BUILD_COMMIT:" flag then
              "-DLLAMA_BUILD_COMMIT:STRING=7b923e6"
            else
              flag
          ) old.cmakeFlags) ++ [
            (pkgs.lib.cmakeFeature "GGML_VULKAN_SHADERC_SOURCE_DIR" "${shadercTree}")
          ];
          preConfigure = ''
            pushd ${finalAttrs.npmRoot}
            LLAMA_BUILD_NUMBER=13368 npm run build
            popd
          '';
          disabledTests = old.disabledTests ++ [ "test-mtmd-impl" ];
        }))
      ];
    };
}
