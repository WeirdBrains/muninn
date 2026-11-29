# Muninn's TUI/CLI (`mnnn`) from the GitHub release tarball (prebuilt, no Rust), patched for Nix
# on Linux. packaging/nix/release.json names the release; update it with each release (after the
# tarballs are published), alongside the TAUR recipes.
{ lib, stdenv, fetchurl, autoPatchelfHook }:

let
  release = lib.importJSON ./release.json;
  src = release.${stdenv.hostPlatform.system} or (throw "muninn: no release for ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation {
  pname = "muninn";
  inherit (release) version;

  src = fetchurl { inherit (src) url sha256; };

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];
  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ stdenv.cc.cc.lib ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 mnnn $out/bin/mnnn
    install -Dm644 -t $out/share/man/man1 man/*.1
    install -Dm644 LICENSE $out/share/licenses/muninn/LICENSE
    install -Dm644 LICENSE-FONTS $out/share/licenses/muninn/LICENSE-FONTS
    runHook postInstall
  '';

  meta = {
    description = "Data goes in, your magic transforms it: ingest, pipelines and sharing in a TUI and CLI (mnnn)";
    homepage = "https://github.com/WeirdBrains/muninn";
    license = lib.licenses.bsd3;
    platforms = [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" ];
    mainProgram = "mnnn";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
