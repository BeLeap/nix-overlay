{
  buildGoModule,
  fetchFromGitHub,
  lib,
  stdenv,
}:
buildGoModule (finalAttrs: {
  pname = "slk";
  version = "0.57.0";

  src = fetchFromGitHub {
    owner = "gammons";
    repo = "slk";
    rev = "v${finalAttrs.version}";
    hash = "sha256-3A0pvAfq29MgWsP+k3DkEAOsrv6QIOwRXZjmzffeS78=";
  };

  vendorHash = "sha256-eQyRkYRRel3uezV44K22l77oBXILRHklUV4quLx5b4Q=";
  subPackages = ["cmd/slk"];
  env.CGO_ENABLED = if stdenv.hostPlatform.isDarwin then "1" else "0";

  ldflags = ["-s" "-w" "-X" "main.version=${finalAttrs.version}"];

  meta = {
    description = "Terminal user interface for Slack";
    homepage = "https://getslk.sh/";
    license = lib.licenses.mit;
    mainProgram = "slk";
    platforms = ["aarch64-darwin" "x86_64-darwin" "aarch64-linux" "x86_64-linux"];
  };
})
