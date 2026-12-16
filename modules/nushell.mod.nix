{self, ...}: {
  perSystem = {pkgs, ...}: let
    nufmtConfig = pkgs.writeText "nufmt.nuon" ''
      {
        indent: 2
      }
    '';
  in {
    packages.nufmt = pkgs.symlinkJoin {
      name = "nufmt";
      paths = [pkgs.nufmt];
      buildInputs = [pkgs.makeWrapper];
      postBuild = ''
        wrapProgram $out/bin/nufmt --add-flags "--config ${nufmtConfig}"
      '';
    };
  };

  homeModules.nushell = {pkgs, ...}: {
    packages = [
      pkgs.nushell
      self.packages.${pkgs.stdenv.hostPlatform.system}.nufmt
    ];
    helix.languages = [
      {
        name = "nu";
        formatter = {
          command = "nufmt";
          args = ["--stdin"];
        };
        auto-format = true;
      }
    ];
  };
}
