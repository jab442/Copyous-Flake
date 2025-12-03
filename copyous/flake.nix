{
  description = "Copyous GNOME Shell Extension";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        
        # Extension Metadata
        uuid = "copyous@boerdereinar.dev";
        version = "1.1.2"; # check https://github.com/boerdereinar/copyous/releases for latest
        
        # Runtime dependencies required by the extension
        runtimeDeps = with pkgs; [
          libgda6  # Required for database storage
          gsound   # Required for sound effects
        ];

      in
      {
       packages.default = pkgs.stdenv.mkDerivation {
          pname = "gnome-shell-extension-copyous";
          inherit version;

          src = pkgs.fetchurl {
            url = "https://github.com/boerdereinar/copyous/releases/download/v${version}/${uuid}.zip";
            sha256 = "sha256-hcnH7x0qCudkdudSXuY24B0YVqWHtS19WKr5cLVvP2U="; 
          };

          # ADDED pkgs.glib here
          nativeBuildInputs = [ pkgs.unzip pkgs.glib ];

          sourceRoot = ".";
          dontBuild = true;

          installPhase = ''
            # --- FIX: Compile the missing schemas ---
            # Ensure glib-compile-schemas is on the PATH for the builder
            export PATH=$PATH:${pkgs.glib}/bin
            
            glib-compile-schemas schemas
            # --------------------------------------
            
            runHook preInstall
            mkdir -p $out/share/gnome-shell/extensions/${uuid}
            cp -r * $out/share/gnome-shell/extensions/${uuid}
            runHook postInstall
          '';
          
          meta = with pkgs.lib; {
            description = "Modern Clipboard Manager for GNOME";
            homepage = "https://github.com/boerdereinar/copyous";
            license = licenses.gpl3Only;
            platforms = platforms.linux;
            maintainers = with maintainers; [ ];
          };
        };

        # Development environment for building from source
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            nodejs_20
            corepack # Contains pnpm
            gnumake
            typescript
            sass
            # System dependencies for GObject Introspection
            libgda6
            gsound
            gobject-introspection
          ];
          
          shellHook = ''
            echo "Environment ready for Copyous development."
            echo "Run 'pnpm install' to setup dependencies."
          '';
        };
      }
    );
}