{
  commonModules.claude = {pkgs, ...}: {
    nixpkgs = {
      allowedUnfreePackages = [pkgs.claude-code];
      overlays = [
        (_: prev: {
          claude-code = prev.claude-code.override {
            manifest = {
              version = "2.1.356";
              platforms =
                builtins.mapAttrs (_: checksum: {
                  binary = "claude.zst";
                  inherit checksum;
                }) {
                  darwin-arm64 = "bdcee01842e850a1acf925be3c528757ff201ee26e5d851c6c7ddaf51f6de6e7";
                  darwin-x64 = "9d3eabe9be63c32f788094f21a97be854e79e25c1b89caa3255a794e1a3a5549";
                  linux-arm64 = "efaaad804861f53dcf649b495eebfd00af446890d84d73c34cd7ef10e415d375";
                  linux-x64 = "5639b2e67d1ff634097a6d600113d422f326afb2ee7d0a0b47f5b565d97aa4dd";
                };
            };
          };
        })
      ];
    };
  };

  homeModules.claude = {
    lib,
    pkgs,
    ...
  }: let
    mcpServers = import ./mcp.nix;
    mcpConfig =
      {
        mcpServers =
          mcpServers
          |> lib.mapAttrs (_: {url}: {
            type = "http";
            inherit url;
          });
      }
      |> builtins.toJSON
      |> pkgs.writeText "claude-mcp-config.json";
    claude = pkgs.symlinkJoin {
      name = "claude-code-wrapped";
      paths = [pkgs.claude-code];
      nativeBuildInputs = [pkgs.makeWrapper];
      postBuild = ''
        wrapProgram $out/bin/claude --add-flags "--mcp-config ${mcpConfig}"
      '';
    };
  in {
    packages = [claude];
    file.home.".claude/CLAUDE.md".value = (import ./instructions.nix).instructions;
  };
}
