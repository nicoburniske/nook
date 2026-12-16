{inputs, ...}: {
  inputs.hex = {
    url = "github:anomalyco/hex/v3.8.1";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  nixosModules.hex = {
    config,
    lib,
    pkgs,
    ...
  }: let
    inherit (lib.kdl) node;
    cfg = config.nook.hex;
    json = pkgs.formats.json {};
    package = lib.meta.addMetaAttrs {
      platforms = ["x86_64-linux" "aarch64-linux"];
    } (pkgs.callPackage "${inputs.hex}/nix/package.nix" {});
    hex = lib.getExe package;
    settings =
      {
        "transcription.model" = cfg.model;
        "transcription.language" = cfg.language;
      }
      // cfg.settings;
    settingsFile = json.generate "hex-settings.json" settings;
    waitForSession = pkgs.writeShellApplication {
      name = "hex-wait-for-session";
      runtimeInputs = [
        pkgs.coreutils
        pkgs.gnugrep
        pkgs.xprop
      ];
      text = builtins.readFile "${inputs.hex}/nix/wait-for-session.sh";
    };
    copyLast = pkgs.writers.writeNuBin "hex-copy-last" ''
      ^${hex} history --limit 1 --json | from json | get entries.0.final_text | ^${pkgs.wl-clipboard}/bin/wl-copy
    '';
  in {
    options.nook.hex = {
      keybind = lib.mkOption {
        type = lib.types.str;
        default = "Mod+R";
        description = "niri keybind used to toggle local dictation";
      };
      copyLastKeybind = lib.mkOption {
        type = lib.types.str;
        default = "Mod+Shift+R";
        description = "niri keybind used to copy the last dictation to the clipboard";
      };
      model = lib.mkOption {
        type = lib.types.str;
        default = "nemotron_3_5_asr";
        description = "transcription model id from hex model list";
      };
      language = lib.mkOption {
        type = lib.types.str;
        default = "auto";
        description = "dictation language code supported by the selected model";
      };
      settings = lib.mkOption {
        inherit (json) type;
        default = {
          "labs.live_text" = true;
          "labs.faster_live_text" = true;
        };
        description = "hex settings applied on service start";
      };
    };
    config = {
      environment.systemPackages = [package];
      compositor.niri.binds = [
        (node cfg.keybind null [] {
            repeat = false;
            hotkey-overlay-title = "Dictation";
          } [
            (node "spawn" null [hex "dictation" "toggle"] {} [])
          ])
        (node cfg.copyLastKeybind null [] {
            repeat = false;
            hotkey-overlay-title = "Copy last dictation";
          } [
            (node "spawn" null [(lib.getExe copyLast)] {} [])
          ])
      ];
      systemd.user.services = {
        hex = {
          description = "Local dictation";
          wantedBy = ["graphical-session.target"];
          partOf = ["graphical-session.target"];
          after = ["graphical-session.target"];
          wants = ["hex-model.service"];
          serviceConfig = {
            Type = "notify";
            NotifyAccess = "main";
            ExecStartPre = [
              (lib.getExe waitForSession)
              "${hex} settings apply ${settingsFile}"
            ];
            ExecStart = "${hex} service";
            EnvironmentFile = "-%h/.local/share/hex/session.env";
            TimeoutStartSec = 35;
            TimeoutStopSec = 30;
            Restart = "on-failure";
            RestartSec = 5;
            UMask = "0077";
          };
        };
        hex-model = {
          description = "Download Hex's selected transcription model";
          wantedBy = ["graphical-session.target"];
          after = ["hex.service"];
          serviceConfig = {
            Type = "exec";
            ExecStart = "${hex} model install";
            Restart = "on-failure";
            RestartSec = 15;
            UMask = "0077";
          };
        };
      };
    };
  };
}
