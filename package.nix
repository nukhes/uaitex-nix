{ lib
, stdenv
, fetchurl
, autoPatchelfHook
, makeShellWrapper
, wrapGAppsHook3
, makeFontsConf
, adwaita-icon-theme
, alsa-lib
, at-spi2-core
, cacert
, cairo
, cups
, dbus
, dconf
, dejavu_fonts
, expat
, fontconfig
, freetype
, gdk-pixbuf
, glib
, glib-networking
, gsettings-desktop-schemas
, gtk3
, harfbuzz
, hicolor-icon-theme
, liberation_ttf
, libdrm
, libgbm
, libglvnd
, libnotify
, libpulseaudio
, librsvg
, libsecret
, libva
, libx11
, libxcb
, libxcomposite
, libxcursor
, libxdamage
, libxext
, libxfixes
, libxi
, libxkbcommon
, libxrandr
, libxrender
, libxscrnsaver
, libxshmfence
, libxtst
, mesa
, nspr
, nss
, pango
, pciutils
, pipewire
, shared-mime-info
, systemd
, vulkan-loader
, wayland
, xdg-utils
, zlib
}:

let
  runtimeLibs = [
    alsa-lib
    at-spi2-core
    cairo
    cups
    dbus
    expat
    fontconfig
    freetype
    gdk-pixbuf
    glib
    gtk3
    harfbuzz
    libdrm
    libgbm
    libglvnd
    libnotify
    libpulseaudio
    librsvg
    libsecret
    libva
    libx11
    libxcb
    libxcomposite
    libxcursor
    libxdamage
    libxext
    libxfixes
    libxi
    libxkbcommon
    libxrandr
    libxrender
    libxscrnsaver
    libxshmfence
    libxtst
    mesa
    nspr
    nss
    pango
    pciutils
    pipewire
    stdenv.cc.cc.lib
    systemd
    vulkan-loader
    wayland
    zlib
  ];

  fontsConf = makeFontsConf {
    fontDirectories = [
      dejavu_fonts
      liberation_ttf
    ];
  };
in
stdenv.mkDerivation rec {
  pname = "uaitex";
  version = "1.4.1";

  src = fetchurl {
    url = "https://uaitex.uaifisica.com.br/downloads/UaiTex-${version}-Linux-x86_64-Instalador.run";
    hash = "sha256-2CmK/dUzR7GQMANSe8c+UhjCVKP7nhr/mIEqPJSFzBs="; # Rode ./update.sh para preencher
  };

  nativeBuildInputs = [
    autoPatchelfHook
    makeShellWrapper
    wrapGAppsHook3
  ];

  buildInputs = runtimeLibs ++ [
    adwaita-icon-theme
    dconf.lib
    glib-networking
    gsettings-desktop-schemas
    hicolor-icon-theme
    shared-mime-info
  ];

  dontUnpack = true;
  dontWrapGApps = true;

  installPhase = ''
    runHook preInstall

    LINHA=$(awk '/^__PAYLOAD_BELOW__$/ { print NR + 1; exit }' "$src")
    tail -n +"$LINHA" "$src" > payload.tar.gz

    mkdir -p unpacked
    tar -xzf payload.tar.gz -C unpacked

    mkdir -p $out/opt/uaitex $out/bin $out/share/applications
    cp -r unpacked/app/* $out/opt/uaitex/

    for s in 16 24 32 48 64 128 256 512; do
      if [ -f "unpacked/icons/''${s}x''${s}/apps/uaitex.png" ]; then
        mkdir -p "$out/share/icons/hicolor/''${s}x''${s}/apps"
        cp "unpacked/icons/''${s}x''${s}/apps/uaitex.png" "$out/share/icons/hicolor/''${s}x''${s}/apps/uaitex.png"
      fi
    done

    cat > $out/share/applications/uaitex.desktop <<EOF
    [Desktop Entry]
    Type=Application
    Name=UaiTex
    GenericName=Editor LaTeX
    Comment=Editor LaTeX com PDF ao lado e compilação offline
    Exec=uaitex %F
    Icon=uaitex
    Terminal=false
    Categories=Office;Education;TextEditor;
    MimeType=text/x-tex;
    Keywords=LaTeX;TeX;PDF;
    StartupWMClass=UaiTex
    EOF

    runHook postInstall
  '';

  postFixup = ''
    makeShellWrapper $out/opt/uaitex/uaitex $out/bin/uaitex \
      "''${gappsWrapperArgs[@]}" \
      --add-flags "--no-sandbox" \
      --add-flags "--ozone-platform-hint=auto" \
      --add-flags "--enable-features=WaylandWindowDecorations" \
      --suffix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibs}" \
      --suffix PATH : "${lib.makeBinPath [ xdg-utils ]}" \
      --suffix XDG_DATA_DIRS : "${lib.makeSearchPath "share" [ adwaita-icon-theme hicolor-icon-theme shared-mime-info ]}" \
      --run 'if [ -z "''${FONTCONFIG_FILE:-}" ] && [ ! -e /etc/fonts/fonts.conf ]; then export FONTCONFIG_FILE="${fontsConf}"; fi' \
      --run 'if [ -z "''${SSL_CERT_FILE:-}" ] && [ ! -e /etc/ssl/certs/ca-certificates.crt ] && [ ! -e /etc/ssl/certs/ca-bundle.crt ]; then export SSL_CERT_FILE="${cacert}/etc/ssl/certs/ca-bundle.crt"; fi' \
      --run 'if [ ! -d /run/opengl-driver/lib ]; then
        export LIBGL_DRIVERS_PATH="''${LIBGL_DRIVERS_PATH:+''${LIBGL_DRIVERS_PATH}:}${mesa}/lib/dri"
        export GBM_BACKENDS_PATH="''${GBM_BACKENDS_PATH:+''${GBM_BACKENDS_PATH}:}${mesa}/lib/gbm"
        export __EGL_VENDOR_LIBRARY_DIRS="''${__EGL_VENDOR_LIBRARY_DIRS:+''${__EGL_VENDOR_LIBRARY_DIRS}:}${mesa}/share/glvnd/egl_vendor.d"
      fi'
  '';

  meta = with lib; {
    description = "Editor LaTeX gratuito e offline desenvolvido pelo Filipe H. C. Menezes";
    homepage = "https://uaitex.uaifisica.com.br/";
    license = licenses.unfree;
    platforms = [ "x86_64-linux" ];
    mainProgram = "uaitex";
  };
}
