{
  lib,
  rustPlatform,
}: let
  cargo = lib.importTOML ../Cargo.toml;
in
  rustPlatform.buildRustPackage {
    pname = "hyprscratch";
    inherit (cargo.package) version;

    src = lib.cleanSource ../.;

    cargoLock.lockFile = ../Cargo.lock;

    doCheck = false;

    postInstall = ''
      install -Dm644 ${../lua/hyprscratch.lua} $out/share/hyprscratch/hyprscratch.lua
    '';

    meta = {
      description = "Improved scratchpad functionality for Hyprland";
      homepage = "https://github.com/sashetophizika/hyprscratch";
      license = lib.licenses.mit;
      mainProgram = "hyprscratch";
    };
  }
