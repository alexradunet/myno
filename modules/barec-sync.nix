# Share Barec configuration, memory, instructions, and skills in separate Syncthing folders;
# never credentials or conversations.
{ lib, ... }:
let
  # Public device IDs; the corresponding private keys never leave each host.
  deviceIDs = {
    balaur = "55ZZ6MK-6BXUCPI-ZCSJZX4-UPPGYGI-GST423O-VJDPU62-RX6TVAK-PHBSGQH";
    zmeu = "MMLIQBA-HUKTOIC-SXSICB4-CJJPNIN-IEUANE5-KUE7JL6-LZSYG3C-6TRLHQE";
  };
in
{
  nixos.modules.common = { config, pkgs, ... }:
  let
    host = config.networking.hostName;
    peer = if host == "balaur" then "zmeu" else "balaur";
    hostAddress = if host == "balaur" then "100.84.46.95" else "100.89.147.41";
    peerAddress = if host == "balaur" then "100.89.147.41" else "100.84.46.95";
    stateHome = "/home/alex/.local/state";

    # Do not source local.env: it is data, not a program. Accept exactly one
    # unquoted KEY=value line for the key Barec's shared config names.
    loadLocalEnv = pkgs.writeShellApplication {
      name = "barec-load-local-env";
      runtimeInputs = [ pkgs.coreutils pkgs.gawk ];
      text = ''
        set -eu
        [ "$#" -ge 1 ] || { printf 'usage: barec-load-local-env --print | COMMAND [ARG...]\n' >&2; exit 2; }
        secret="$HOME/.config/barec/local.env"
        [ -f "$secret" ] && [ ! -L "$secret" ] && [ -r "$secret" ] || {
          printf 'Create a regular ~/.config/barec/local.env file (mode 600).\n' >&2
          exit 1
        }
        [ "$(stat -c '%a:%u' "$secret")" = "600:$(id -u)" ] || {
          printf 'local.env must be owned by you and have mode 600.\n' >&2
          exit 1
        }
        OPENROUTER_API_KEY=$(awk '
          /^OPENROUTER_API_KEY=/ {
            if (found++) exit 2
            value = substr($0, index($0, "=") + 1)
            if (value == "" || value ~ /[[:space:]\r\n]/ ||
                index(value, "\"") || index(value, sprintf("%c", 39))) exit 3
          }
          END { if (found == 1) print value }
        ' "$secret") || {
          printf 'local.env needs one raw OPENROUTER_API_KEY=value line, without spaces or quotes.\n' >&2
          exit 1
        }
        [ -n "$OPENROUTER_API_KEY" ] || {
          printf 'OPENROUTER_API_KEY is missing from local.env.\n' >&2
          exit 1
        }
        if [ "$1" = "--print" ]; then
          [ "$#" -eq 1 ] || { printf '%s\n' '--print takes no other arguments' >&2; exit 2; }
          printf '%s\n' "$OPENROUTER_API_KEY"
          exit 0
        fi
        export OPENROUTER_API_KEY
        exec "$@"
      '';
    };

    peerServer = pkgs.writeShellApplication {
      name = "barec-peer-server";
      runtimeInputs = [ pkgs.coreutils loadLocalEnv ];
      text = ''
        set -eu
        umask 077
        [ "$#" -eq 0 ] || { printf 'usage: barec-peer-server < task-on-stdin\n' >&2; exit 2; }
        task=$(cat)
        [ -n "$task" ] || { printf 'empty task\n' >&2; exit 1; }
        work="$HOME/.local/state/barec/peer-workdir"
        mkdir -p "$work"
        chmod 700 "$work"
        cd "$work"
        exec barec-load-local-env /run/current-system/sw/bin/barec -p "$task"
      '';
    };
  in
  {
    services.syncthing = {
      enable = true;
      user = "alex";
      group = "users";
      dataDir = "${stateHome}/syncthing";
      configDir = "${stateHome}/syncthing/config";
      databaseDir = "${stateHome}/syncthing/database";
      guiAddress = "127.0.0.1:8384";
      openDefaultPorts = false;
      # Update our peer and folder without deleting unrelated GUI configuration.
      overrideDevices = false;
      overrideFolders = false;
      settings = {
        options = {
          listenAddresses = [ "tcp://${hostAddress}:22000" ];
          globalAnnounceEnabled = false;
          localAnnounceEnabled = false;
          relaysEnabled = false;
          natEnabled = false;
          crashReportingEnabled = false;
          urAccepted = -1;
        };
        devices = lib.mapAttrs (name: id:
          { inherit id; }
          // lib.optionalAttrs (name != host) {
            addresses = [ "tcp://${if name == "balaur" then "100.84.46.95" else "100.89.147.41"}:22000" ];
          }
        ) deviceIDs;
        folders.barec = {
          id = "alex-barec-config";
          label = "Barec config";
          path = "/home/alex/.config/barec";
          devices = [ "balaur" "zmeu" ];
          ignorePatterns = [
            "/config.lock"
            "/local.env"
            "/secrets.env"
            "/.env"
            "/sessions"
            "/memory" # lived here before programs.barec.memoryDir moved it to /mynos/memory
            "/skills" # global skills live in /mynos/skills and synchronize separately
            ".stversions"
            "*.key"
            "*.pem"
            "id_*"
          ];
          versioning = {
            type = "staggered";
            fsPath = "${stateHome}/syncthing/versions/barec";
            cleanupIntervalS = 3600;
            params.maxAge = "31536000"; # 365 days; the REST API uses seconds.
          };
        };
        folders.barec-memory = {
          id = "alex-barec-memory";
          label = "Barec memory";
          path = "/mynos/memory";
          devices = [ "balaur" "zmeu" ];
          versioning = {
            type = "staggered";
            fsPath = "${stateHome}/syncthing/versions/memory";
            cleanupIntervalS = 3600;
            params.maxAge = "31536000"; # 365 days; the REST API uses seconds.
          };
        };
        folders.barec-agents = {
          id = "alex-barec-agents";
          label = "Barec global instructions";
          path = "/mynos/agents";
          devices = [ "balaur" "zmeu" ];
          versioning = {
            type = "staggered";
            fsPath = "${stateHome}/syncthing/versions/agents";
            cleanupIntervalS = 3600;
            params.maxAge = "31536000"; # 365 days; the REST API uses seconds.
          };
        };
        folders.barec-skills = {
          id = "alex-barec-skills";
          label = "Barec global skills";
          path = "/mynos/skills";
          devices = [ "balaur" "zmeu" ];
          versioning = {
            type = "staggered";
            fsPath = "${stateHome}/syncthing/versions/skills";
            cleanupIntervalS = 3600;
            params.maxAge = "31536000"; # 365 days; the REST API uses seconds.
          };
        };
        folders.wiki = {
          id = "alex-wiki";
          label = "Mynos wiki";
          path = "/mynos/wiki";
          devices = [ "balaur" "zmeu" ];
          versioning = {
            type = "staggered";
            fsPath = "${stateHome}/syncthing/versions/wiki";
            cleanupIntervalS = 3600;
            params.maxAge = "31536000"; # 365 days; the REST API uses seconds.
          };
        };
      };
    };

    # PrivateUsers would not map the alex account into the service namespace.
    # Keep the default private mount namespace and all other sandboxing intact.
    systemd.services.syncthing.serviceConfig.PrivateUsers = lib.mkForce false;

    networking.firewall.interfaces.tailscale0 = {
      allowedTCPPorts = [ 22000 ];
    };

    systemd.services.syncthing = {
      after = [ "tailscaled.service" ];
      wants = [ "tailscaled.service" ];
    };

    systemd.services.syncthing-init = {
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
    };

    programs.bash.interactiveShellInit = ''
      if [ -r "$HOME/.config/barec/local.env" ]; then
        if OPENROUTER_API_KEY=$(barec-load-local-env --print); then
          export OPENROUTER_API_KEY
        else
          printf '%s\n' 'Fix ~/.config/barec/local.env; Barec credentials were not loaded.' >&2
        fi
      fi
    '';

    environment.systemPackages = [
      loadLocalEnv
      (pkgs.writeShellApplication {
        name = "ask-barec-peer";
        runtimeInputs = [ pkgs.openssh pkgs.coreutils ];
        text = ''
          set -eu
          if [ "$#" -lt 2 ] || [ "$1" != "${peer}" ]; then
            printf 'usage: ask-barec-peer ${peer} TASK...\n' >&2
            exit 2
          fi
          shift
          task=$(printf '%s ' "$@")
          task=''${task% }
          # The remote host uses its own credentials; this host never sends its API key.
          # The one-shot conversation stays in the remote host's local Barec state.
          printf '%s\n' "$task" |
            ssh -o BatchMode=yes -o ConnectTimeout=10 "alex@${peerAddress}" \
              /run/current-system/sw/bin/barec-peer-server
        '';
      })
      peerServer
    ];
  };
}
