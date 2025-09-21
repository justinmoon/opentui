{
  description = "OpenTUI development environment with Zig 0.14.1";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };
        zig = pkgs.zig_0_14;
      in {
        devShells.default = pkgs.mkShell {
          name = "opentui";
          packages = with pkgs; [
            zig
            bun
            pkg-config
          ];
        };

        packages.zig-example = pkgs.stdenv.mkDerivation {
          pname = "opentui-zig-example";
          version = "unstable";
          src = self;
          nativeBuildInputs = [ zig pkgs.pkg-config ];
          buildPhase = ''
            export ZIG_GLOBAL_CACHE_DIR=$TMPDIR/zig-global
            export ZIG_LOCAL_CACHE_DIR=$TMPDIR/zig-local
            mkdir -p "$ZIG_GLOBAL_CACHE_DIR" "$ZIG_LOCAL_CACHE_DIR"
            pushd packages/core/src/zig > /dev/null
            ${zig}/bin/zig build build-zig-example
            popd > /dev/null
          '';
          installPhase = ''
            pushd packages/core/src/zig > /dev/null
            mkdir -p $out/bin
            cp zig-out/bin/opentui_zig_basic_tui $out/bin/
            popd > /dev/null
          '';
        };

        formatter = pkgs.alejandra;
      }
    );
}
