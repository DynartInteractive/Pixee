# AVIF, HEIC and PSD image-format plugins (source)

Three small Qt 6 image plugins, vendored as source so a Linux build of Pixee can
read `.avif`, `.heic` and `.psd` where the distro has no Qt 6 package for them (Ubuntu
24.04 / Mint 22 only ship Qt 5 ones). `scripts/make-deb.sh` builds all three and puts
them in the `.deb`. The Windows counterpart is the prebuilt tree in
[`../imageformats`](../imageformats/README.md).

| Folder | Plugin | Upstream | Version | Licence | Links |
|---|---|---|---|---|---|
| `avif/` | `libqavif.so` | [novomesk/qt-avif-image-plugin](https://github.com/novomesk/qt-avif-image-plugin) `src/` | v0.10.9 (`786609b`) | BSD-2-Clause (`util_p.h`: LGPL-2.0-or-later) | libavif |
| `heif/` | `libkimg_heif.so` | [KDE KImageFormats](https://invent.kde.org/frameworks/kimageformats) `src/imageformats/heif*`, `util_p.h` | v6.10.0 | LGPL-2.0-or-later | libheif |
| `psd/` | `libkimg_psd.so` | KImageFormats `src/imageformats/psd*`, `scanlineconverter*`, `fastmath_p.h`, `util_p.h` | v6.10.0 | LGPL-2.0-or-later (`fastmath_p.h`: BSD-3-Clause) | QtGui only |

The sources are unmodified. Only the `.pro` files are ours: plain
`TEMPLATE = lib` / `CONFIG += plugin` projects, because the upstream build
systems do not work everywhere Pixee is built (see below).

## Why these versions

- **HEIF and PSD are pinned to KImageFormats 6.10.0 on purpose.** It is the newest
  release whose HEIF handler compiles against **Qt 6.4 and libheif 1.17**, the
  versions on the oldest release the `.deb` supports. 6.11 adds an EXIF helper
  that needs Qt 6.5+, and current releases need Qt 6.10 and libheif 1.19. Check
  both floors before bumping it.
- KImageFormats as a whole needs CMake, ECM and a much newer Qt; the HEIF
  handler alone needs only QtGui and libheif, which is why it is built alone.
- The AVIF plugin's own `.pro` loads the `qt_plugin` / `qt_build_config` qmake
  features, which a Qt from the online installer does not ship (qmake then
  builds an application and the link fails on `main`).

## Building

```sh
sudo apt install libavif-dev libheif-dev
mkdir build && cd build
qmake6 ../imageformats.pro        # or ~/Qt/<version>/gcc_64/bin/qmake
make && make install              # into that Qt's plugins/imageformats
```

`PLUGINDIR=<dir>` on the qmake line installs to `<dir>/imageformats` instead.
The `.deb` uses `/usr/lib/pixee/plugins`, a private directory `Pixee.cpp` adds
to Qt's plugin search path, so the package cannot collide with a distro package
that ships a plugin of the same name.

At runtime HEIC also needs libheif's HEVC decoder, a separate package on
Debian and Ubuntu: `libheif-plugin-libde265`. Without it the format is listed
and no file opens.
