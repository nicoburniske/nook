{inputs, ...}: {
  inputs.opencode = {
    url = "github:anomalyco/opencode/v2.4.2";
    flake = false;
  };

  homeModules.opencode = {pkgs, ...}: let
    src = inputs.opencode;
    # upstream hashes.json is stale for x86_64-linux at this tag
    hashes = (pkgs.lib.importJSON "${src}/nix/hashes.json").nodeModules // {x86_64-linux = "sha256-RXrwbOwbYAHuofiv5pgvXCmXlbNhOCrvLmDOT8FjiNs=";};
    node_modules = pkgs.callPackage "${src}/nix/node_modules.nix" {
      rev = src.shortRev;
      hash = hashes.${pkgs.stdenv.hostPlatform.system};
    };
    opencode = pkgs.callPackage "${src}/nix/opencode.nix" {inherit node_modules;};
    # desktop provides the browser pane that agent browser tools attach to
    desktop = (pkgs.callPackage "${src}/nix/desktop.nix" {inherit opencode;}).overrideAttrs (old: {
      # build script ignores the cli dist that desktop.nix stages
      postPatch =
        old.postPatch
        + ''
          substituteInPlace packages/desktop/script/build.ts \
            --replace-fail '"../cli/dist"' 'process.env.OPENCODE_CLI_DIST ?? "../cli/dist"'
        '';
    });
  in {
    packages = [opencode desktop];
  };
}
