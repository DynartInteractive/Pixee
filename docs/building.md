# Building from Source

## Debian and derivatives (Debian 13 Trixie, Ubuntu 24.04+, Linux Mint 22+)

```sh
sudo apt install build-essential qt6-base-dev qt6-base-dev-tools qt6-l10n-tools
qmake6 Pixee.pro
make
./Pixee
```

Qt only builds in PNG, BMP, GIF, ICO and JPEG support. For **WebP** — plus TIFF, TGA,
WBMP, MNG and ICNS — install the extra plugin pack:

```sh
sudo apt install qt6-image-formats-plugins
```

No rebuild is needed: Pixee derives its extension list from
`QImageReader::supportedImageFormats()` at startup, so restarting the app is enough.
The `Supported image formats:` line it logs on launch tells you what was picked up.

**AVIF, HEIC and PSD** have no Qt 6 package on Ubuntu 24.04 / Mint 22
(`qt5-avif-image-plugin` and `kimageformat-plugins` are both Qt 5, so a Qt 6 build
will not load them). The plugin sources are vendored in
[`thirdparty/imageformats-src`](../thirdparty/imageformats-src/README.md) with plain
qmake projects, so no CMake or KDE build tooling is required:

```sh
sudo apt install libavif-dev libheif-dev libheif-plugin-libde265
mkdir build-imageformats && cd build-imageformats
qmake6 ../thirdparty/imageformats-src/imageformats.pro
make
sudo make install
```

`make install` writes `libqavif.so`, `libkimg_heif.so` and `libkimg_psd.so` into the plugin directory of
**the Qt that qmake belongs to**, and it has to be the Qt Pixee runs on. For a Qt from
the online installer use its own qmake (`~/Qt/6.11.1/gcc_64/bin/qmake`); the plugins
then land under `~/Qt/...` and `make install` needs no sudo. The `.deb` does all of
this itself, see below.

## Other platforms

With Qt 6.6+ and qmake installed:

```sh
qmake Pixee.pro
make            # nmake / mingw32-make on Windows
./Pixee
```

The build copies the `themes/` directory next to the executable on every build, so the dark theme works out of the box.

## Windows: portable & installer

Build with the **MSVC 2022 64-bit** Qt kit (not MinGW), from an **x64 Native Tools Command Prompt for VS** — so `nmake`/`cl` are on `PATH` and the VC++ runtime gets bundled:

```cmd
:: self-contained folder + zip
scripts\make-portable.bat C:\Qt\6.11.1\msvc2022_64

:: the above, then wrapped into dist\Pixee-<ver>-setup.exe (needs Inno Setup 6)
scripts\build-installer.bat
```

The installer registers Pixee in Explorer's **Open with…** for the image types it bundles. It's currently **unsigned**, so SmartScreen warns on first run (*More info → Run anyway*). See [`docs/installer.md`](installer.md) for the association details and how to add Azure code-signing.

Both the app `.exe` and `setup.exe` carry the app icon, generated from the same SVG as the Linux hicolor icon. The `.ico` is checked in at [`resources/icons/Pixee.ico`](../resources/icons/Pixee.ico) so a build needs no image tooling — after editing `resources/icons/net.dynart.Pixee.svg`, regenerate and commit it with `scripts\make-icon.bat` (needs ImageMagick 7 with the librsvg delegate).
### Windows: extra image formats (HEIC / AVIF / PSD / XCF / WebP)

Two independent plugin sets, both **MSVC-only** — the kit must be `msvc2022_64`, as these plugins won't load into a MinGW build:

- **HEIC/HEIF, AVIF, PSD, XCF** — prebuilt KDE [kimageformats](https://invent.kde.org/frameworks/kimageformats) plugins are committed in [`thirdparty\imageformats\`](../thirdparty/imageformats/README.md). `make-portable.bat` bundles them **automatically** on an MSVC build (plugins → `imageformats\`, codec DLLs → next to `Pixee.exe`). No extra step — just build with the MSVC kit as above.

**WebP, AVIF, HEIC and PSD are required.** `make-portable.bat` refuses a MinGW kit and fails if the finished folder lacks any of the four plugins, so a missing *Qt Image Formats* component stops the build instead of producing a portable without WebP.
- **WebP** (plus TIFF, TGA, ICNS, …) — Qt's own *Qt Image Formats* add-on, which is **not installed by default**. Add it once via the Qt Maintenance Tool → *Add or remove components* → **Qt 6.11.1 → MSVC 2022 64-bit → Qt Image Formats**. `windeployqt` then bundles `qwebp.dll` into the portable automatically on the next build.

To regenerate the prebuilt kimageformats plugins from source (e.g. after upgrading Qt), see [`docs/windows-extra-image-formats.md`](windows-extra-image-formats.md).

## Linux: portable

```sh
scripts/make-portable.sh            # --help for options
```

Produces the self-contained `Pixee-portable/` folder plus `Pixee-<ver>-portable.tar.gz`. There is no `windeployqt` on Linux, so the script does the deploy itself: it walks the binary's shared-library dependencies, bundles everything that isn't part of a base Linux system into `lib/`, copies the Qt plugins the app actually uses into `plugins/` (image formats, the SQLite driver behind the thumbnail cache, the xcb/wayland platform plugins), and repeats the walk over those plugins.

Run it with either `./Pixee` (the binary carries an `$ORIGIN/lib` RPATH) or `./Pixee.sh` (a launcher that sets `LD_LIBRARY_PATH`/`QT_PLUGIN_PATH`). The GL, X11, glib and fontconfig stacks are deliberately **not** bundled — those must come from the host to work with its drivers.

## Linux: .deb

```sh
sudo apt install dpkg-dev libavif-dev libheif-dev   # on top of the build packages above
scripts/make-deb.sh                 # --help for options
```

Produces `dist/pixee_<ver>_<arch>.deb`, the package attached to GitHub releases. It is the opposite trade to the portable: **no Qt is bundled**, the package depends on the distro's Qt 6, so it is under 1 MB and Qt is updated by apt. The script runs `Pixee.pro`'s own `make install` with `PREFIX=/usr` into a staging root, lets `dpkg-shlibdeps` work out the library dependencies, and adds by hand the ones Qt only loads at runtime (the SQLite driver, the platform plugins, Qt's image-format pack for WebP and libheif's HEVC decoder as `Depends`; the SVG, Wayland and GTK-theme plugins as `Recommends`).

**WebP, AVIF, HEIC and PSD work out of the box** (the four formats every release must read). WebP comes from the distro's `qt6-image-formats-plugins`. AVIF, HEIC and PSD have no Qt 6 package on Ubuntu 24.04 / Mint 22, so the script builds the three plugins in [`thirdparty/imageformats-src`](../thirdparty/imageformats-src/README.md) and ships them in `/usr/lib/pixee/plugins`, a private directory Pixee adds to Qt's plugin path at startup. Building the package therefore also needs `libavif-dev` and `libheif-dev`.

**Build it on the oldest release you want to support.** The dependency versions come from the build machine, so a package built on Ubuntu 24.04 / Mint 22 (Qt 6.4) installs there and on anything newer, including Debian 13; one built on a newer release will refuse to install on 24.04. It must be built with the distro's `qmake6`, not a Qt from the online installer.

Install and remove:

```sh
sudo apt install ./dist/pixee_<ver>_amd64.deb
sudo apt remove pixee
```

It is a binary package for manual download, not a Debian source package: there is no `debian/` tree, and it is not meant for a PPA or the Debian archive. Exiv2 is not linked, so the metadata panel shows the Qt-only basics plus embedded text chunks.

## Linux: Flatpak

```sh
flatpak install flathub org.kde.Platform//6.11 org.kde.Sdk//6.11 org.flatpak.Builder
flatpak run org.flatpak.Builder --user --install --force-clean build packaging/net.dynart.Pixee.yml
flatpak run net.dynart.Pixee
```

The manifest builds from the working tree, so no tag or commit is needed to try it. Packaging files live in [`packaging/`](../packaging/); [`docs/flatpak.md`](flatpak.md) covers what the sandbox changes about the app and the permissions it needs, and [`docs/flathub-requirements.md`](flathub-requirements.md) is the submission checklist. Pixee is **not on Flathub yet**.
