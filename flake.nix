# DO-NOT-EDIT: file was auto-generated using 'just gen'
{
  description = "dendritic multi host nix config";
  inputs = {
    agenix = {
      inputs = {
        darwin.follows = "";
        home-manager.follows = "";
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
      };
      url = "github:ryantm/agenix";
    };
    apple-silicon = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:nix-community/nixos-apple-silicon";
    };
    flake-parts = {
      inputs.nixpkgs-lib.follows = "nixpkgs";
      url = "github:hercules-ci/flake-parts";
    };
    helium-nix = {
      inputs = {
        nixpkgs.follows = "nixpkgs";
        nixpkgs-darwin.follows = "nixpkgs";
        utils.inputs.systems.follows = "systems";
      };
      url = "github:schembriaiden/helium-browser-nix-flake";
    };
    helix-steel = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:mattwparas/helix/steel-event-system";
    };
    hex = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:anomalyco/hex/v3.4.0";
    };
    niri = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:dividebysandwich/niri/main";
    };
    nix-darwin = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:LnL7/nix-darwin";
    };
    nix-tidy = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "path:./tidy";
    };
    nixpkgs.url = "github:NixOS/nixpkgs/c399e1b7fb90789e3e032784ef8ad98ba9907169";
    noctalia = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:noctalia-dev/noctalia/v5.1.0";
    };
    noctalia-greeter = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:noctalia-dev/noctalia-greeter/v1.5.0";
    };
    opencode = {
      flake = false;
      url = "github:anomalyco/opencode/v2.4.2";
    };
    scd = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:nicoburniske/steam-controller-daemon/master";
    };
    self.lfs = true;
    seni = {
      inputs = {
        nix-darwin.follows = "nix-darwin";
        nixpkgs.follows = "nixpkgs";
      };
      url = "github:nicoburniske/seni";
    };
    smithay = {
      flake = false;
      url = "github:dividebysandwich/smithay/master";
    };
    systems.url = "github:nix-systems/default";
  };
  nixConfig = {experimental-features = ["nix-command" "flakes" "pipe-operators"];};
  outputs = inputs: import ./flake.output.nix inputs;
}
