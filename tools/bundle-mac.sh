#!/bin/sh
set -eu

usage() {
    printf 'usage: %s /path/to/vena-binary\n' "${0##*/}" >&2
}

die() {
    printf 'bundle-mac.sh: %s\n' "$*" >&2
    exit 1
}

cleanup() {
    status=$?
    trap - EXIT HUP INT TERM
    if [ -n "${STAGE:-}" ] && [ -e "$STAGE" ]; then
        rm -rf "$STAGE" || true
    fi
    if [ -n "${OLD:-}" ] && [ -e "$OLD" ]; then
        if [ -e "$APP" ] || [ -L "$APP" ]; then
            rm -rf "$OLD" || true
        elif mv "$OLD" "$APP"; then
            OLD=""
        else
            printf 'bundle-mac.sh: previous bundle left at %s\n' "$OLD" >&2
            OLD=""
        fi
    fi
    exit "$status"
}

if [ "$#" -ne 1 ]; then
    usage
    exit 1
fi

BIN=$1
if [ -z "$BIN" ]; then
    die "binary path is empty"
fi
case $BIN in
    /*) ;;
    *) BIN="$PWD/$BIN" ;;
esac

if [ ! -e "$BIN" ]; then
    die "binary not found: $1"
fi
if [ -d "$BIN" ]; then
    die "binary path is a directory: $1"
fi
if [ ! -f "$BIN" ]; then
    die "binary path is not a regular file: $1"
fi
if [ ! -r "$BIN" ]; then
    die "binary is not readable: $1"
fi
if [ ! -x "$BIN" ]; then
    die "binary is not executable: $1"
fi

case $0 in
    */*) script_dir=${0%/*} ;;
    *) script_dir=. ;;
esac
SCRIPT_DIR=$(CDPATH='' cd -- "$script_dir" && pwd -P) || die "cannot resolve script directory"
REPO_ROOT=$(CDPATH='' cd -- "$SCRIPT_DIR/.." && pwd -P) || die "cannot resolve repository root"
BUILD_DIR=$REPO_ROOT/build
APP=$BUILD_DIR/Vena.app

if [ -L "$BUILD_DIR" ]; then
    die "refusing to use symlink build directory: $BUILD_DIR"
fi
if [ -e "$BUILD_DIR" ] && [ ! -d "$BUILD_DIR" ]; then
    die "build path exists and is not a directory: $BUILD_DIR"
fi
if [ -L "$APP" ]; then
    die "refusing to replace symlink: $APP"
fi
if [ -e "$APP" ] && [ ! -d "$APP" ]; then
    die "refusing to replace non-directory: $APP"
fi
if [ -d "$APP" ] && { [ ! -f "$APP/Contents/Info.plist" ] || [ ! -f "$APP/Contents/MacOS/Vena" ]; }; then
    die "refusing to replace directory that is not a Vena bundle: $APP"
fi

mkdir -p "$BUILD_DIR" || die "cannot create build directory: $BUILD_DIR"

STAGE=""
OLD=""
trap cleanup EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

STAGE=$(mktemp -d "$BUILD_DIR/.Vena.app.XXXXXX") || die "cannot create staging directory in $BUILD_DIR"
mkdir "$STAGE/Contents" "$STAGE/Contents/MacOS" || die "cannot create bundle directories"
chmod 755 "$STAGE" "$STAGE/Contents" "$STAGE/Contents/MacOS" || die "cannot set directory permissions"

cp "$BIN" "$STAGE/Contents/MacOS/Vena" || die "failed to copy binary: $BIN"
chmod 755 "$STAGE/Contents/MacOS/Vena" || die "cannot set executable permissions"

FONT_SRC=$REPO_ROOT/assets/fonts
FONT_DST=$STAGE/Contents/Resources/Fonts
mkdir -p "$FONT_DST" || die "cannot create font directory: $FONT_DST"
for font in OpenMono-Regular.ttf OpenMono-Medium.ttf OpenMono-SemiBold.ttf OpenMono-Bold.ttf OFL.txt; do
    if [ ! -f "$FONT_SRC/$font" ]; then
        die "font asset missing: $FONT_SRC/$font"
    fi
    cp "$FONT_SRC/$font" "$FONT_DST/$font" || die "failed to copy font asset: $font"
    chmod 644 "$FONT_DST/$font" || die "cannot set font permissions: $font"
done

cat > "$STAGE/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleDisplayName</key>
    <string>Vena</string>
    <key>CFBundleExecutable</key>
    <string>Vena</string>
    <key>CFBundleIdentifier</key>
    <string>com.vena.Vena</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>Vena</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>0.0.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
EOF
chmod 644 "$STAGE/Contents/Info.plist" || die "cannot set Info.plist permissions"

if command -v plutil >/dev/null 2>&1; then
    plutil -lint "$STAGE/Contents/Info.plist" >/dev/null || die "Info.plist failed validation"
fi

if [ -e "$APP" ]; then
    OLD=$(mktemp -d "$BUILD_DIR/.Vena.app.previous.XXXXXX") || die "cannot create backup path"
    rmdir "$OLD" || die "cannot prepare backup path"
    mv "$APP" "$OLD" || die "cannot move existing bundle aside: $APP"
fi

if ! mv "$STAGE" "$APP"; then
    die "cannot install bundle at $APP"
fi
STAGE=""

if [ -n "$OLD" ] && [ -e "$OLD" ]; then
    if ! rm -rf "$OLD"; then
        printf 'bundle-mac.sh: warning: could not remove previous bundle: %s\n' "$OLD" >&2
    fi
fi
OLD=""

printf '%s\n' "$APP"
