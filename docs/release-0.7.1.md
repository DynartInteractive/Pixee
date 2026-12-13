# Pixee 0.7.1

A small release, mostly for Linux: the `.deb` now opens **AVIF, HEIC and Photoshop
files** out of the box, the way the Windows builds already do. Plus four keys
in the viewer.

## Image formats

- **AVIF, HEIC and PSD in the `.deb`.** The package opens `.avif`,
  `.heic` / `.heif` and `.psd` / `.psb` files with no extra setup. Ubuntu 24.04
  and Linux Mint 22 have no Qt 6 plugin package for any of these, so 0.7.0
  could not read them there; the package now carries its own three plugins, in
  a private folder (`/usr/lib/pixee/plugins`) so they cannot clash with
  anything the distribution installs later.
- **WebP is no longer optional.** It came from a *recommended* package, which
  apt can be told to skip; it is now a dependency.
- **These four formats are a rule from here on.** Every Pixee package, on
  Windows and Linux, has to read WebP, AVIF, HEIC and PSD, and the build
  scripts refuse to produce one that does not.

## Viewer

- **`Home` / `End` / `PgUp` / `PgDn`.** `Home` and `End` jump to the first and
  last image of the folder, `PgUp` and `PgDn` move 10 images at a time,
  stopping at the ends. Like `←` / `→`, they ask about an unsaved edit first.

## Downloads

**Linux:** `pixee_0.7.1_amd64.deb` installs on 64-bit Ubuntu 24.04, Linux
Mint 22, Debian 13 or later with `sudo apt install ./pixee_0.7.1_amd64.deb`.
It uses the system's Qt 6, so it is a 0.5 MB download and apt pulls in what is
missing.

**Windows:** `Pixee-0.7.1-setup.exe` (installer) and
`Pixee-0.7.1-portable.zip` for 64-bit Windows 10 or later. The Windows builds
already read all four formats; what is new for them is the four viewer keys.
Both are **unsigned**, so SmartScreen warns on first run
(*More info → Run anyway*).

On other distributions build it as a Flatpak from
`packaging/net.dynart.Pixee.yml` or `make install` under a prefix.
