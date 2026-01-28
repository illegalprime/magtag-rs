{
  lib,
  stdenv,
  fetchurl,
  fetchzip,
  autoPatchelfHook,
  libgcc,
  libz,
  system,
}: let
  version = "1.92.0.0";
  base_url = "https://github.com/esp-rs/rust-build/releases/download";
  arch = {
    "aarch64-darwin" = "aarch64-apple-darwin";
    "aarch64-linux" = "aarch64-unknown-linux-gnu";
    "x86_64-linux" = "x86_64-unknown-linux-gnu";
  }."${system}";
  hash = {
    "aarch64-darwin" = "c092b776b496d72b86b2c40edf049b73e95fc4ac1215241d5812abcd4f754514";
    "aarch64-linux" = "0c61f7a294ab63d19202b4e490215fe989b5e1d839227595794d714890dc3217";
    "x86_64-linux" = "bcb091806a3e125f0f6ab85215c1eb7174fbc38839759765509e9dd25565eb95";
  }."${system}";
  rust-src = fetchzip {
    url = "${base_url}/v${version}/rust-src-${version}.tar.xz";
    sha256 = "sha256-nMTDpzKnjanFe8ttqPBYbIOcC3/f8HD7FgyzT4yO4M4=";
  };
in stdenv.mkDerivation {
  name = "rust-xtensa";
  inherit version;
  src = fetchurl {
    url = "${base_url}/v${version}/rust-${version}-${arch}.tar.xz";
    sha256 = hash;
  };
  
  nativeBuildInputs = lib.optional stdenv.isLinux [
    autoPatchelfHook
  ];

  buildInputs = [
    libgcc
    libz
    stdenv.cc.cc.lib
  ];

  dontStrip = stdenv.isDarwin;

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -r cargo/* $out/
    cp -r rustc/* $out/
    cp -r clippy-preview/* $out/
    cp -r rust-docs/* $out/
    cp -r rust-docs-json-preview/* $out/
    cp -r rustfmt-preview/* $out/
    cp -r rust-std-${arch}/* $out/
    cp -r ${rust-src}/rust-src/* $out/
    runHook postInstall
  '';
}
