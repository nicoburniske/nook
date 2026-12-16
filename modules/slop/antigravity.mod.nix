{
  commonModules.antigravity = {pkgs, ...}: {
    nixpkgs = {
      allowedUnfreePackages = [pkgs.antigravity-cli];
      overlays = [
        (_: prev: let
          version = "1.5.32";
          wholeVersion = "${version}-6473668667244544";
          sources = {
            x86_64-linux = {
              url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/${wholeVersion}/linux-x64/cli_linux_x64.tar.gz";
              hash = "sha512-9q2acert9EMn6ZIzNrWZdWbSxCqWCHG33JALOP1qgIezf10qadFV74hSksdt5lXNcNDEwpyeD1WSu39olRJVRQ==";
            };
            aarch64-linux = {
              url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/${wholeVersion}/linux-arm/cli_linux_arm64.tar.gz";
              hash = "sha512-twyI/MQoUXCAorOXi1F6hby97WzpDXL+t7N37jVhU2/LWKGOSiUMyFPKLuBqM4pZJUHJQK5RyQW/a+7EEjLuFg==";
            };
            aarch64-darwin = {
              url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/${wholeVersion}/darwin-arm/cli_mac_arm64.tar.gz";
              hash = "sha512-3rN3143zEMKgPfqTCSvFbyDbQVKhTZ7an4FhUzSigI84aeJ7TdxjmF3KvCPogWn1tKc9uaom+bk6OjBp3KCexg==";
            };
          };
        in {
          antigravity-cli = prev.antigravity-cli.overrideAttrs {
            inherit version;
            src = prev.fetchurl (sources.${prev.stdenv.hostPlatform.system}
              or (throw "Unsupported system: ${prev.stdenv.hostPlatform.system}"));
          };
        })
      ];
    };
  };

  homeModules.antigravity = {
    config,
    pkgs,
    ...
  }: let
    agentPolicy = import ./instructions.nix;
    mcpServers = import ./mcp.nix;
    inherit (agentPolicy) allowedCommands forbiddenCommands;

    syncPermissions = pkgs.writers.writeNu "seni-antigravity-permissions" ''
      def main [directory: path, policy: string] {
        let settings_path = $directory | path join "settings.json"
        let settings = if ($settings_path | path exists) { open $settings_path } else { {} }
        let rules = $policy | from json
        let existing = $settings.permissions? | default {}
        let permissions = $existing | merge {
          allow: ($existing.allow? | default [] | append $rules.allow | uniq)
          deny: ($existing.deny? | default [] | append $rules.deny | uniq)
        }

        mkdir $directory
        let temporary = mktemp -p $directory
        $settings | upsert permissions $permissions | to json | save --force $temporary
        mv --force $temporary $settings_path
      }
    '';

    antigravity = pkgs.symlinkJoin {
      name = "antigravity-cli-wrapped";
      paths = [pkgs.antigravity-cli];
      nativeBuildInputs = [pkgs.makeWrapper];
      postBuild = ''
        wrapProgram $out/bin/agy --add-flags "--mode auto"
      '';
    };
  in {
    packages = [antigravity];
    file.home = {
      ".gemini/config/GEMINI.md".value = agentPolicy.instructions;
      ".gemini/config/mcp_config.json".value = {inherit mcpServers;} |> builtins.toJSON;
    };

    effect.antigravity-permissions.exec = [
      syncPermissions
      "${config.path.home}/.gemini/antigravity-cli"
      (builtins.toJSON {
        allow = map (command: "command(${command})") allowedCommands;
        deny = map (command: "command(${command})") forbiddenCommands;
      })
    ];
  };
}
