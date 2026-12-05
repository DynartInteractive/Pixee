<p align="center">
  <img src="docs/pixee-icon-256.png" width="128" height="128" alt="Pixee icon">
</p>

<h1 align="center">Pixee</h1>

<p align="center">A responsive, minimalist image manager built on Qt 6.</p>

<p align="center"><a href="https://pixee.dynart.net"><strong>pixee.dynart.net</strong></a></p>

<p align="center">
  <img src="https://img.shields.io/badge/Qt-6-41CD52?logo=qt&logoColor=white" alt="Qt 6">
  <img src="https://img.shields.io/badge/C%2B%2B-17-00599C?logo=cplusplus&logoColor=white" alt="C++17">
  <img src="https://img.shields.io/badge/Platform-Windows%20·%20Linux-555555" alt="Platform">
  <img src="https://img.shields.io/badge/License-MIT-blue" alt="License">
</p>

<p align="center">
  <img src="docs/screenshot-list-v3.jpg" alt="Pixee browsing a folder of images as a thumbnail grid"><br>
  <em>List view</em>
</p>

## ⬇️ Download

**Windows** — [**Installer** (`Pixee-0.6.0-setup.exe`)](https://github.com/DynartInteractive/Pixee/releases/download/v0.6.0/Pixee-0.6.0-setup.exe) · [**Portable** (`Pixee-0.6.0-portable.zip`)](https://github.com/DynartInteractive/Pixee/releases/download/v0.6.0/Pixee-0.6.0-portable.zip)

The installer adds Pixee to Explorer's **Open with…**; the portable is a folder — unzip and run `Pixee.exe`. Both are **unsigned** for now, so SmartScreen warns on first run (*More info → Run anyway*).

**Linux** — [**`.deb`** (`pixee_0.7.0_amd64.deb`)](https://github.com/DynartInteractive/Pixee/releases/download/v0.7.0/pixee_0.7.0_amd64.deb) for 64-bit Ubuntu 24.04, Linux Mint 22, Debian 13 or later. Install it with `sudo apt install ./pixee_0.7.0_amd64.deb`; it uses the system's Qt 6, which apt pulls in. On other distributions you can [build a Flatpak](docs/building.md#linux-flatpak) in three commands, or [build from source](docs/building.md). Pixee is not on Flathub yet.

**macOS** — no ready-made download yet; [build from source](docs/building.md).

Older versions are on the [releases page](https://github.com/DynartInteractive/Pixee/releases).

## ✨ What it does

- **Browse folders as a thumbnail grid** — fast, also on a network share. Folders show their first picture on the icon, and thumbnails are remembered between runs.
- **Find things** — sort by name or date, filter the list by name as you type (`Ctrl + F`), and type a path with suggestions for the sub-folders.
- **View images** — fit to window, 1:1, zoom and pan, fullscreen, and instant previous / next.
- **Quick edits in the viewer** — rotate, flip, and crop (with an optional fixed ratio such as 2 : 3), then Save or Save As.
- **Colour adjustment** — live brightness, contrast, saturation, hue and gamma sliders; hold `B` to compare with the original.
- **Histogram and metadata panels** — tone distribution with clipping readout; dimensions, file details, camera data (EXIF), and the generation data that AI tools store in PNG files.
- **File operations** — copy, move, rename, delete to the recycle bin, new folder, drag and drop. When a file already exists, the two are shown side by side so you choose by eye.
- **Batch rename** — find and replace or a numbered pattern, with a preview of every new name.
- **Save As** — convert an image to another format, with a quality slider for JPEG and WebP.
- **Open with** — send the selected images to an editor of your choice.
- **Many formats** — JPEG, PNG, WebP, GIF, BMP, ICO, and with extra plugins HEIC, AVIF, PSD and more. Pixel art stays sharp when enlarged.
- **Yours to adjust** — settings for the start folder, thumbnail size and viewer behaviour, five languages (English complete, the others in progress), themes, and plugins written in JavaScript.

<p align="center">
  <img src="docs/screenshot-view-v3.jpg" alt="Pixee showing a single image in the viewer, with the Metadata, Adjust and Histogram docks stacked down the right-hand side"><br>
  <em>Image view with Metadata, Adjust and Histogram docks</em>
</p>

Every feature is described in detail, with screenshots, in [docs/features.md](docs/features.md).

## ⌨️ Keys to start with

| Shortcut | Action |
|---|---|
| `Enter` / Double-click | Open a folder or an image; in the viewer, back to the list |
| `←` / `→` | Previous / next image |
| `+` / `-` | Zoom in / out |
| `0` / `1` | Fit to window / actual size |
| `F11` | Fullscreen |
| `R` / `Shift + R` | Rotate right / left |
| `C` | Crop (`Enter` applies, `Esc` cancels) |
| `Ctrl + S` / `Ctrl + Shift + S` | Save / Save As… |
| `Ctrl + F` | Filter the list by name |
| `F5` | Refresh the folder |
| `Del` / `Shift + Del` | Delete to the recycle bin / permanently |
| `F` / `M` / `A` / `H` / `T` | Show or hide the Folders / Metadata / Adjust / Histogram / Tasks panel |

The full list is in [docs/keyboard.md](docs/keyboard.md).

## 📚 More

| | |
|---|---|
| [Features](docs/features.md) | Everything Pixee does, in detail |
| [Keyboard and mouse](docs/keyboard.md) | All shortcuts, for the browser and the viewer |
| [Metadata](docs/metadata.md) | The metadata panel, and enabling full EXIF / IPTC / XMP |
| [Theming](docs/theming.md) | Changing the look without rebuilding |
| [Plugins](docs/plugins.md) | Writing a plugin in JavaScript |
| [Changelog](CHANGELOG.md) | What changed in each version |
| [Future improvements](docs/future-improvements.md) | What is planned |
| [Building from source](docs/building.md) | Linux, Windows, portable builds, the installer, Flatpak |
| [Flatpak](docs/flatpak.md) | What the sandbox changes about the app; the Flathub checklist is in [flathub-requirements.md](docs/flathub-requirements.md) |
| [Architecture](docs/architecture.md) | Threads, cache and models in short |

## 📄 License

[MIT](LICENSE) — © 2024 DynartInteractive.
