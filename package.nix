{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  buildFHSEnv,
  writeShellScript,
  gtk3,
  glib,
  gdk-pixbuf,
  webkitgtk_4_1,
  libsoup_3,
  at-spi2-core,
  cairo,
  pango,
  harfbuzz,
  fontconfig,
  freetype,
  dbus,
  dconf,
  glib-networking,
  gsettings-desktop-schemas,
  shared-mime-info,
  hicolor-icon-theme,
  adwaita-icon-theme,
  alsa-lib,
  libpulseaudio,
  libdrm,
  libgbm,
  mesa,
  libGL,
  libx11,
  libxcursor,
  libxxf86vm,
  libxrandr,
  libxi,
  libxext,
  libxrender,
  libxtst,
  libxfixes,
  libxcomposite,
  libxdamage,
  libxinerama,
  libxcb,
  libxkbcommon,
  wayland,
  nss,
  nspr,
  expat,
  zlib,
  libpng,
  libjpeg,
  libwebp,
  libxml2,
  sqlite,
  libsecret,
  libnotify,
  gst_all_1,
  xdg-utils,
  xrandr,
  xrdb,
  xset,
  xmodmap,
  ...
}:

let
  sources = builtins.fromJSON (builtins.readFile ./sources.json);
  version = lib.replaceStrings [ "~" ] [ "-" ] sources.version;

  launcher = stdenv.mkDerivation {
    pname = "vimeworld-launcher-unwrapped";
    inherit version;

    src = fetchurl {
      inherit (sources) url hash;
    };

    nativeBuildInputs = [ dpkg ];

    unpackPhase = ''
      dpkg-deb -x "$src" .
    '';

    installPhase = ''
      mkdir -p "$out/lib/vimeworld"
      install -Dm755 usr/lib/vimeworld/vimeworld-launcher "$out/lib/vimeworld/vimeworld-launcher"
      install -Dm644 usr/lib/vimeworld/version "$out/lib/vimeworld/version"
    '';

    meta = {
      description = "VimeWorld launcher (unwrapped .deb payload)";
      homepage = "https://vimeworld.com";
      license = lib.licenses.unfree;
      platforms = [ "x86_64-linux" ];
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    };
  };

  runScript = writeShellScript "vimeworld-launcher-run" ''
    set -eu

    SYSTEM_DIR=${lib.escapeShellArg "${launcher}/lib/vimeworld"}
    APP_DIR="''${XDG_DATA_HOME:-$HOME/.local/share}/vimeworld-launcher"
    APP_BIN="$APP_DIR/vimeworld-launcher"
    STAMP="$APP_DIR/.package-version"

    PACKAGE_VERSION="$(cat "$SYSTEM_DIR/version" 2>/dev/null || echo unknown)"
    if [ ! -x "$APP_BIN" ] || [ "$(cat "$STAMP" 2>/dev/null || true)" != "$PACKAGE_VERSION" ]; then
      mkdir -p "$APP_DIR"
      cp "$SYSTEM_DIR/vimeworld-launcher" "$APP_BIN.tmp"
      chmod 755 "$APP_BIN.tmp"
      mv -f "$APP_BIN.tmp" "$APP_BIN"
      printf '%s\n' "$PACKAGE_VERSION" > "$STAMP"
    fi

    export XDG_DATA_DIRS=${lib.escapeShellArg (lib.concatStringsSep ":" [
      "${gtk3}/share"
      "${gsettings-desktop-schemas}/share"
      "${shared-mime-info}/share"
      "${hicolor-icon-theme}/share"
      "${adwaita-icon-theme}/share"
      "${gdk-pixbuf}/share"
      "/usr/local/share"
      "/usr/share"
    ])}''${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}

    export GDK_PIXBUF_MODULE_FILE=/usr/lib/gdk-pixbuf-2.0/2.10.0/loaders.cache
    export GIO_EXTRA_MODULES=/usr/lib/gio/modules
    export GSETTINGS_SCHEMA_DIR=${lib.escapeShellArg "${gsettings-desktop-schemas}/share/glib-2.0/schemas"}

    export PATH=${lib.makeBinPath [
      xdg-utils
      xrandr
      xrdb
      xset
      xmodmap
    ]}:"$PATH"

    exec "$APP_BIN" "$@"
  '';
in
buildFHSEnv {
  name = "vimeworld";
  executableName = "vimeworld";

  targetPkgs = pkgs: [
    gtk3
    glib
    gdk-pixbuf
    webkitgtk_4_1
    libsoup_3
    at-spi2-core
    cairo
    pango
    harfbuzz
    fontconfig
    freetype
    dbus
    dconf
    glib-networking
    gsettings-desktop-schemas
    shared-mime-info
    hicolor-icon-theme
    adwaita-icon-theme

    libx11
    libxcursor
    libxxf86vm
    libxrandr
    libxi
    libxext
    libxrender
    libxtst
    libxfixes
    libxcomposite
    libxdamage
    libxinerama
    libxcb
    libxkbcommon
    wayland
    libdrm
    libgbm
    mesa
    libGL

    alsa-lib
    libpulseaudio
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-libav

    nss
    nspr
    expat
    zlib
    libpng
    libjpeg
    libwebp
    libxml2
    sqlite
    libsecret
    libnotify

    xdg-utils
    xrandr
    xrdb
    xset
    xmodmap
  ];

  inherit runScript;

  extraInstallCommands = ''
    install -Dm644 ${launcher}/lib/vimeworld/version $out/share/vimeworld/version

    mkdir -p $out/share/applications $out/share/icons/hicolor/512x512/apps
    cat > $out/share/applications/vimeworld.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=VimeWorld
GenericName=Minecraft Launcher
Comment=Лаунчер для игры на серверах VimeWorld
Exec=vimeworld %U
Icon=vimeworld
Terminal=false
Categories=Game;
Keywords=minecraft;vimeworld;
StartupWMClass=vimeworld
EOF
    install -Dm644 ${./vimeworld.png} $out/share/icons/hicolor/512x512/apps/vimeworld.png
  '';

  meta = {
    description = "VimeWorld launcher for Linux";
    homepage = "https://vimeworld.com";
    downloadPage = "https://launcher.vimeworld.com/VimeWorld.deb";
    license = lib.licenses.unfree;
    mainProgram = "vimeworld";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };

  passthru = {
    inherit launcher;
    updateScript = ./update.sh;
  };
}
