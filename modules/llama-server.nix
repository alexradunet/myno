# llama-server as a systemd user service, so barec has a server to talk to
# the moment it opens. barec has no default server: to use this one, set in
# ~/.config/barec/config.json "api_base": "http://localhost:8080/v1" (--port
# 8080 below) and "context_window", which barec does not ask the server for.
#
# The service reuses whatever llama-cpp package modules/llama-cpp.nix puts
# in alex's profile (currently their v1.2.0 Vulkan override), so the two
# never drift apart; the filter matches its pname "llama-cpp".
#
# Model: the Qwen4-35B-A3B Q4_K_M shards in ~/models — edit `model` below
# to test another one (llama-server loads the remaining shards from the
# first file). Vulkan offload goes to the Radeon 890M through RADV
# (modules/graphics.nix); the render node is world-rw, so the user service
# needs no extra groups. The Vulkan loader finds /run/opengl-driver ICDs
# without env vars (verified with vulkaninfo in a bare shell).
#
# First start takes minutes (35B Q4 load + Vulkan init) — watch with
#   journalctl --user -u llama-server -f
# and open barec only once the log says the server is listening; barec's
# connect retries are short and will give up before a cold load finishes.
# After login the service starts on its own (wantedBy default.target).
{ ... }:
{
  nixos.modules.balaur = { config, lib, ... }:
    let
      llamaPkg = builtins.head (builtins.filter
        (p: lib.hasPrefix "llama-cpp" (p.pname or ""))
        config.users.users.alex.packages);
      model = "/home/alex/models/Qwen4-35B-A3B-Q4_K_M-00001-of-00003.gguf";
    in
    {
      systemd.user.services.llama-server = {
        description = "llama-server (Vulkan, Radeon 890M) — the OpenAI-compatible server barec talks to";
        wantedBy = [ "default.target" ];
        serviceConfig = {
          ExecStart = "${llamaPkg}/bin/llama-server -m ${model} --jinja -c 131072 --port 8080";
          Restart = "on-failure";
          RestartSec = "10s";
        };
      };
    };
}
