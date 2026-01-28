{
  description = "Rust Platform for the Adafruit Magtag ESP-S2 SOC";

  inputs.nixpkgs.url = github:NixOS/nixpkgs/nixpkgs-25.11-darwin;
  inputs.flake-utils.url = github:numtide/flake-utils;
  inputs.esp-tools-json = {
    url = https://raw.githubusercontent.com/espressif/esp-idf/refs/tags/v5.5.2/tools/tools.json;
    flake = false;
  };

  outputs = {
    self, nixpkgs, flake-utils, ...
  } @ inputs: flake-utils.lib.eachDefaultSystem (system:
    let
      overlay = self: super: {
        rust-xtensa = super.callPackage ./nix/rust-xtensa.nix {
          inherit system;
        };
        # NOTE: since this is an attr set we don't want callPackage to insert .override
        esp-tools-bin = import ./nix/esp-tools-bin.nix {
          inherit system;
          inherit (inputs) esp-tools-json;
          inherit (super) lib runCommand fetchurl gnutar;
        };
      };
      pkgs = import nixpkgs {
        overlays = [ overlay ];
        inherit system;
      };
    in
    {
      packages = pkgs.esp-tools-bin // {
        inherit (pkgs)
          rust-xtensa
          ;
      };

      devShells.default = with pkgs; mkShell {
        name = "esp32s2";
        packages = [
          rust-xtensa
          esp-generate
          probe-rs-tools
          espflash
        ] ++ esp-tools-bin.forBoard "esp32s2";
      };
    }
  );
}
