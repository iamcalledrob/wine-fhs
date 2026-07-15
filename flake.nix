{
  description = "Wrap prebuilt Wine tarballs in an FHS environment";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }: {
    lib.wrapWineFhs = { pkgs, url, hash, version ? "custom" }:
      let
        wineBuild = pkgs.stdenvNoCC.mkDerivation {
          pname = "wine-prebuilt-unwrapped";
          inherit version;
          src = pkgs.fetchurl { inherit url hash; };
          dontBuild = true;
          dontConfigure = true;
          dontFixup = true;
          # In case the tarball doesn't unpack into a single folder, normalise it
          # Experience shows some prebuilt releases don't unpack into a root folder.
          unpackPhase = ''
            mkdir extracted
            tar -xf $src -C extracted
            tops=( extracted/*/ )
            if [[ ''${#tops[@]} -eq 1 ]]; then
              sourceRoot="''${tops[0]}"whitespace
            else
              sourceRoot=extracted
            fi
          '';
          installPhase = ''
            mkdir -p $out
            cp -a --no-preserve=ownership . $out/
          '';
        };

        wineLibs = pkgs: with pkgs; [
          freetype
          fontconfig

          libx11
          libxext
          libxfixes
          libxrandr
          libxrender
          libxi
          libxcursor
          libxinerama
          libxxf86vm
          libxcomposite
          libxcb

          # OpenGL
          libGL
          mesa
          libdrm
          vulkan-loader

          # Audio
          alsa-lib
          libpulseaudio

          # Crypto/TLS
          openssl
          gnutls

          # Input
          SDL2

          # Networking/misc
          cups
          dbus
          libpcap
          libva
          ncurses
          libunwind
          zlib

          # USB
          libusb1
          p11-kit
          udev

          # Gstreamer
          gst_all_1.gstreamer
          gst_all_1.gst-plugins-base
          gst_all_1.gst-plugins-good
        ];

        fhsBase = {
          multiArch = true;
          targetPkgs = _: [ wineBuild ];
          multiPkgs = pkgs: wineLibs pkgs;
        };

      in pkgs.buildFHSEnv (fhsBase // {
        name = "wine-${version}";

        runScript = pkgs.writeShellScript "wine-run" ''
          export PATH="${wineBuild}/bin:$PATH"
          export WINELOADER="${wineBuild}/bin/wine"
          export WINESERVER="${wineBuild}/bin/wineserver"
          exec "${wineBuild}/bin/''${WINE_CMD:-wine}" "$@"
        '';

        extraInstallCommands = ''
          # expose all wine tools in PATH
          for prog in wine wineboot winecfg wineconsole winedbg \
                      winefile winemine winepath wineserver \
                      msiexec notepad regedit regsvr32; do
            if [ -e "${wineBuild}/bin/$prog" ]; then
              ln -sf $out/bin/wine-${version} $out/bin/$prog 2>/dev/null || true
            fi
          done
        '';

        passthru = { inherit wineBuild; };

        meta =  {
          description = "Prebuilt Wine ${version} in FHS environment";
          platforms = [ "x86_64-linux" ];
          mainProgram = "wine";
        };
      });
  };
}