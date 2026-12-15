{
  homeModules.manga-downloader = {pkgs, ...}: let
    version = "28.2.0";
    sources = {
      x86_64-linux = {
        target = "linux-amd64";
        sha256 = "564bdff809f40a217151203055c807b63e470d18fdd99ef378c21d19b5dfb529";
      };
      aarch64-linux = {
        target = "linux-arm64";
        sha256 = "f518880dd49025025b98be6b2d204a853f62e137650557290065680b68c93b96";
      };
      x86_64-darwin = {
        target = "darwin-amd64";
        sha256 = "3974b5cf2db1dec40816421d39bdf2b9aafcb51caf66605df805d3449fad792f";
      };
      aarch64-darwin = {
        target = "darwin-arm64";
        sha256 = "2f6a61f3f4dc669180d11de3ef0d92418da550029a8bfb38c5c2a068fd8cce22";
      };
    };
    source = sources.${pkgs.stdenv.hostPlatform.system};
    manga-downloader = pkgs.stdenvNoCC.mkDerivation {
      pname = "manga-downloader";
      inherit version;

      src = pkgs.fetchurl {
        url = "https://github.com/elboletaire/manga-downloader/releases/download/v${version}/manga-downloader-v${version}-${source.target}.tar.gz";
        inherit (source) sha256;
      };

      sourceRoot = ".";

      installPhase = ''
        install -Dm755 manga-downloader $out/bin/manga-downloader
      '';
    };
  in {
    packages = [manga-downloader];
  };
}
