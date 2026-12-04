{
  fetchurl,
  lib,
  stdenvNoCC,
}:
stdenvNoCC.mkDerivation (finalAttrs: let
  assets = {
    aarch64-darwin = {
      platform = "darwin_arm64";
      hash = "sha256-CH2FHNSVU+eQthNpPV4ffKC1+tBD6heS7NVqwOR3vZ8=";
    };
    x86_64-darwin = {
      platform = "darwin_x86_64";
      hash = "sha256-4CzbNaPIxLg1XkNEYomjPYg+ZgSk8RuN/vVUW04hjwQ=";
    };
    aarch64-linux = {
      platform = "linux_arm64";
      hash = "sha256-p2YdcR7ekKRdOZCe37XgIcKCDBYCKTzW3vXqRtyBl8Y=";
    };
    x86_64-linux = {
      platform = "linux_x86_64";
      hash = "sha256-1mTp/Gge64ZlWhJZY+8jIWJJFn5WoDgx9VcaS1dJQHM=";
    };
  };
  asset = assets.${stdenvNoCC.hostPlatform.system};
in {
  pname = "slk";
  version = "0.57.0";

  src = fetchurl {
    url = "https://github.com/gammons/slk/releases/download/v${finalAttrs.version}/slk_${finalAttrs.version}_${asset.platform}.tar.gz";
    inherit (asset) hash;
  };

  sourceRoot = ".";
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 slk "$out/bin/slk"
    runHook postInstall
  '';

  meta = {
    description = "Terminal user interface for Slack";
    homepage = "https://getslk.sh/";
    license = lib.licenses.mit;
    mainProgram = "slk";
    platforms = builtins.attrNames assets;
    sourceProvenance = [lib.sourceTypes.binaryNativeCode];
  };
})
