{
  system,
  esp-tools-json,
  lib,
  runCommand,
  fetchurl,
  gnutar,
}:
# TODO: filter out invalid system
# TODO: patch elfs for linux
let
  inherit (builtins)
    attrValues
    elem
    elemAt
    filter
    fromJSON
    readFile
    ;
  inherit (lib)
    filterAttrs
    genAttrs'
    ;
  arch = {
    "x86_64-linux" = "linux-amd64";
    "aarch64-linux" = "linux-arm64";
    "armv6l-linux" = "linux-armel";
    "armv7l-linux" = "linux-armhf";
    "i686-linux" = "linux-i686";
    "x86_64-darwin" = "macos";
    "aarch64-darwin" = "macos-arm64";
  }."${system}";
  tools = (fromJSON (readFile esp-tools-json)).tools;
  tools' = filter (t: t.install != "never") tools;
  makeTool = t: let
      package = elemAt t.versions 0;
      forArch = package."${arch}" or package.any;
      tarball = fetchurl {
        url = forArch.url;
        sha256 = forArch.sha256;
      };
      pname = t.name;
      version = package.name;
    in
    runCommand "${pname}-${version}" {
      passthru = {
        inherit (t) supported_targets install;
      };
    } ''
      mkdir -p $out
      ${gnutar}/bin/tar -xvf ${tarball} --strip-components=1 -C $out
    '';
  allTools = genAttrs' tools' (t: {
    name = t.name;
    value = makeTool t;
  });
in
allTools // {
  forBoard = board: let
    checkSupported = n: t: elem board t.supported_targets;
    filtered = filterAttrs checkSupported allTools;
    in attrValues filtered;
}