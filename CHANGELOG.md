# Changelog

All notable changes to Pixee are documented here. The format is loosely based
on [Keep a Changelog](https://keepachangelog.com/), and the project follows
[Semantic Versioning](https://semver.org/) (pre-1.0: features bump the minor,
fixes bump the patch).

## [0.7.1] — 2026-12-13

### Added

- **AVIF, HEIC and PSD in the `.deb`.** The Linux package now opens `.avif`,
  `.heic` / `.heif` and Photoshop `.psd` / `.psb` files without any extra setup, and WebP support is a hard
  dependency instead of a recommendation. Ubuntu 24.04 and Mint 22 have no
  Qt 6 plugin for these formats, so the package carries its own three, built
  from `thirdparty/imageformats-src` and kept in a private folder
  (`/usr/lib/pixee/plugins`).

- **`Home` / `End` / `PgUp` / `PgDn` in the viewer.** `Home` and `End` jump to
  the first and last image of the folder, `PgUp` and `PgDn` move 10 images at
  a time, stopping at the ends. Like `←` / `→`, they ask about an unsaved edit
  first.

## [0.7.0] — 2026-11-10

### Added

- **Single-key panel toggles.** `F`, `M`, `A`, `H` and `T` show or hide the
  Folders, Metadata, Adjust, Histogram and Tasks panels, while browsing and in
  the viewer alike; the letters are shown in the `View` menu. To make room,
  the viewer's **flip horizontal moved from `H` to `Shift + H`** (flip
  vertical stays on `V`).
- **Image position in the viewer.** The right end of the status bar shows
  where you are in the folder (`3 / 10`) while an image is open. It counts
  the images the viewer walks, so a name filter narrows it, and a delete or
  move shortens it.
- **See and change the remembered Copy to / Move to folders.** The context
  menu's `Copy to "…"` / `Move to "…"` items only had room for the folder's
  name; the full path was in the registry and nowhere else. Hovering the item
  now shows the full path in a tooltip, and `Settings → File operations` lists
  both folders in full, where they can be pointed elsewhere or cleared (a
  cleared one hides its menu item).
- **Copy path.** The right-click menu of the file list and the viewer gains
  **Copy path** (`Ctrl + Shift + C`), which puts the full path on the
  clipboard as plain text, with no file attached: paste it into a chat, a
  terminal or a file dialog and you get the path, not a copy of the file. A
  multi-selection copies one path per line. A toast shows what was copied.
- **Filter the folder by name with `Ctrl + F`.** A strip opens under the
  path bar; type and the grid keeps only the names that contain the text,
  folders included. `*` and `?` make it a whole-name pattern (`*.png`). The
  status bar shows how many of the folder's images are on screen, the viewer
  walks only the matches, `Esc` clears, and entering another folder drops it.
- **The Metadata, Adjust and Histogram panels remember separately whether
  they are open while browsing and while viewing**, the way the folder tree
  already hides in the viewer and comes back afterwards. Open the Histogram in
  the viewer and it stays there for every image, but the grid gets its full
  width back when you leave; close Metadata while browsing and it is still
  there the next time you open an image.

### Fixed

- **Pixee's icon appeared on unrelated Start-menu search results** (Terminal,
  iTunes…) once Pixee was the default handler for `.png`, and survived every
  icon-cache reset. The installer registered the *app* icon as the icon of
  image files, and Windows reads some of its own icons out of `.png` files.
  The installer now registers the stock picture-file icon for image documents
  instead, on both the ProgID and the *Open with* entry. (The portable has no
  installer; the one-line registry fix is in `docs/installer.md`.)
- **The status bar said "Images: 0 | Folders: 0" for a folder entered for
  the first time**, startup included, until something made it recount. The
  counts were written before the folder's listing had arrived; they now
  update when it lands.
- **Dragging images into Discord (and other Chromium-based apps) was refused.**
  On Windows a drag from Pixee reached them as a link and as text as well as
  a file list; Discord took it for a link, and web apps that accept text
  pasted the file path next to the image. A Pixee drag now arrives exactly as
  one from Explorer does: a file list and nothing else.
- **The crop bar has square corners**, like everything else in the dark theme.
- **Closing the viewer in a large folder left the file list in the wrong
  place.** The list did scroll to the image you had been looking at, but a
  moment later the grid re-flowed to a different width and took the scroll
  position with it, by an amount that grew with how far down the folder the
  image was; in a folder of thousands you could land at the bottom. The list
  now keeps that image in view through the re-flow.
- **A file operation that failed said nothing.** The task knew why (a
  Delete on a drive without a Recycle Bin, a source that could not be read,
  a destination that could not be written) but its entry left the Tasks
  panel the moment it finished, taking the message with it. A failure now
  shows the reason in a notification, naming the file; a batch with several
  failures says how many and shows the first.

## [0.6.0] — 2026-10-14

### Added

- **Eight new settings** in `Edit → Settings…`, now on four pages. *General*:
  theme (any folder under `themes/`, or Qt's own look) and where Pixee starts
  — the last folder, your home folder, the drive list, or a folder you pick.
  *Thumbnails*: how many thumbnails decode in parallel (the shipped two suits
  a network share; a local disk can take more) and the cell size — 128, 192
  or 256 px, drawn from the same cached thumbnails so a denser grid costs no
  re-decode. *Viewer*: whether the plain mouse wheel flips images or zooms
  (`Ctrl` + wheel does the other), and whether an image opens fitted only
  when larger than the window, always fitted, or at 1:1. *File operations*:
  ask before deleting to the recycle bin (permanent delete always asks), and
  the JPEG / WebP quality `File → Save` writes with. Language, theme and the
  decoder count are read at startup; Save says so in one notice when one of
  them changed. The rest apply as soon as you press Save.

- **JavaScript plugins** — a plugin is a folder with a `plugin.json` and a
  script, dropped at `<data dir>/plugins/<name>/`. Whatever it registers shows
  up under a new **Plugins** menu, which stays hidden when you have none. This
  first iteration gives a plugin the current selection, the current folder and
  a log; async HTTP, dialogs and progress-tracked jobs come next. Each plugin
  runs in its own JavaScript engine, so one cannot interfere with another, and
  a broken plugin is skipped with an explanation instead of stopping Pixee
  from starting. See [`docs/plugins.md`](docs/plugins.md).

### Changed

- **The Windows data folder moved to `%LOCALAPPDATA%`** —
  `C:\Users\<you>\AppData\Local\Dynart\Pixee` instead of `~/.pixee`. Your
  thumbnail cache is carried across automatically on first run, and a user
  theme left in the old folder keeps working. `AppData\Local` rather than
  `AppData\Roaming` is deliberate: the thumbnail database is a cache that grows
  with your library, and a roaming profile would copy all of it to the server
  on every login. Linux and macOS now resolve through the same call and are
  unchanged on Linux (`~/.local/share/Dynart/Pixee`).
- **The path bar is the same height as the Folders title** next to it, so the
  two read as one strip (the dark theme's padding was a pixel short).

### Fixed

- **The crop bar could sit on top of a marquee handle** and there was no way
  to get it out of the way. It now has a dotted grip at its left end; drag it
  anywhere over the image. The position lasts for that crop only — the next
  crop starts with the bar back at the top centre.
- **Opening an image from a hidden folder showed the drive list instead.**
  Pixee keeps hidden folders (`AppData`, say) out of its listings, and the
  startup walk down to the image's folder stopped at the last visible one.
  An image passed on the command line, or a hidden path typed into the path
  bar, now opens where it should: the one hidden folder on the way is added
  to the tree, the way Explorer shows a hidden folder you navigate into by
  name. Hidden images named on the command line open too.

## [0.5.1] — 2026-10-07

A bug-fix release from a full code review (`review.md`). Several file
operations could permanently lose files; none of them can now.

### Fixed

- **Overwrite never deletes the file it was meant to keep.** Moving an item into
  the folder it already lives in, a case-only rename (`IMG.jpg` → `img.jpg`) on
  Windows, *Save As* with the dialog's defaults (onto the source itself), and
  *File → Save* on a format Qt can read but not write (GIF, SVG) all deleted the
  file. Each is now caught before any prompt; a move into the same folder is
  refused, and Save offers Save As instead.
- **A failed Overwrite leaves the existing file in place.** Copies and image
  saves are written to a temporary file and swapped in only when complete;
  moves and renames set the old file aside and put it back if they fail.
- **A cross-volume move checks the copy before removing the source**, so a full
  disk or a dropped network share can no longer leave a truncated copy and no
  original. Moves keep the file's modification date.
- **Delete no longer silently becomes a permanent delete** on drives without a
  Recycle Bin / Trash (most network shares) — it stops with a message;
  Shift+Delete still deletes permanently.
- **Unsaved viewer edits are no longer dropped** when closing the window or
  clicking a folder in the tree; quitting while file operations run asks first.
  An edit counts as saved only once the write succeeds.
- **After Save, going back to the image shows the saved version**, not the
  pre-edit decode (which a second edit would then have saved over the first).
- **Dragging files between two Pixee windows** (or from Explorer) with Shift no
  longer lets the source delete files the destination is still moving.
- **Crashes:** clicking Abort on a task group that finishes while the
  confirmation is open, and browsing a folder holding a malformed JPEG (an
  out-of-bounds read in the EXIF thumbnail parser).
- **Thumbnails:** background fill no longer stalls after scrolling back and
  forth over a large file; memory is released when leaving a folder (it used to
  grow by ~200 KB per thumbnail for the whole session); a file that failed while
  still being written is retried once it changes; mirrored EXIF orientations and
  extremely thin images render correctly.
- **Viewer:** images over 64 megapixels open; a file that can't be opened says
  so; the mouse wheel steps one image per notch on high-resolution wheels and
  touchpads; crop mode ignores the wheel and survives resizing the window.
- **Smaller fixes:** renaming a file to or from an image extension updates its
  thumbnail; Save As acts on the selected image; Rename, New folder, Batch
  rename and Save As reject names Windows would refuse or alter (`CON`, a
  trailing dot, `:`); Batch rename handles case-only renames, `{n}` inside file
  names and folder names containing dots; Cut is kept on the clipboard when a
  paste does nothing; drag-and-drop over the folder tree expands collapsed
  folders and auto-scrolls.

## [0.5.0] — 2026-09-20

Keyboard-driven navigation in the path bar, an editable *Open with* list, and a
dark theme that finally covers the parts Qt left to the operating system — which
also fixes a menu bar that was unreadable on Windows 11.

### Added

- **Path-bar sub-folder suggestions** — typing drops down the sub-folders of the
  directory left of the caret, as full paths. Up/Down walk them, Enter descends
  into the highlighted one and immediately offers its children, so a deep tree is
  walkable from the keyboard alone; Esc closes the list and Enter then navigates
  as before. The listing is read off-thread and cached per directory, so a slow
  share doesn't stutter your typing.
- **Editable *Open with* programs** — an Edit button beside Add and Remove,
  sharing one dialog, so a mistyped label or a path that moved after an upgrade
  no longer means deleting the entry and re-adding it.
- **About reports the environment** — the Qt version, the platform style and the
  OS, alongside the build timestamp. A screenshot of that box is now enough to
  explain why the same build looks different on two machines.

### Fixed

- **Menus, dialogs and tooltips follow the dark theme.** They were never named in
  the stylesheet, so the native style painted them from the system palette. On
  Windows 11 that produced a **menu bar with black text on the app's own dark
  background** — the Windows 11 style paints no menu-bar background at all,
  while Windows 10's fills it light. Menu bar, menus, dialogs, message boxes,
  buttons, inputs, sliders, lists, tables and tooltips are all themed now.
- **Shift+Delete permanently deletes again**, on the file list and in the viewer.
  `QShortcut`'s `StandardKey` constructor also claims Shift+Del for Cut, and the
  collision silently disabled both; Cut is bound explicitly to Ctrl+X now.
- **The `.exe` and the installer carry the app icon** — previously only the
  window did.
- **The Folders dock title is translatable** — it was the one dock title that
  wasn't.

## [0.4.0] — 2026-09-17

Linux packaging. Pixee can now be built and installed as a Flatpak, which also
gives it the desktop integration it never had on Linux: an app icon, a launcher
entry and app-store metadata. Nothing about the Windows build changes except
that the window finally carries an icon.

### Linux packaging

- **Flatpak** — `packaging/net.dynart.Pixee.yml` builds against the KDE 6.11
  runtime. `flatpak run org.flatpak.Builder --user --install --force-clean build
  packaging/net.dynart.Pixee.yml` and you have it; the manifest builds from the
  working tree, so no tag or commit is needed to try one.
- **More image formats, for free** — the KDE runtime bundles kimageformats, so
  the Flatpak reads HEIC/HEIF, AVIF, JPEG XL, PSD/PSB, XCF, KRA, ORA, DDS, QOI
  and SVG without the plugin juggling the Windows build needs.
- **Desktop integration** — a desktop entry with MIME associations (Pixee shows
  up in your file manager's *Open with*), AppStream metadata for software
  centres, and an app icon. The window is tied to its desktop entry via
  `setDesktopFileName`, which is what Wayland reads the icon from.
- **`make install`** — `Pixee.pro` now installs under `$$PREFIX` (default
  `/usr/local`) following the freedesktop layout, replacing the old
  `/opt/Pixee/bin` default.
- **Not on Flathub yet** — see [`docs/flathub-requirements.md`](docs/flathub-requirements.md)
  for what's left.

### Changed

- **The Linux data folder moved to the XDG location** —
  `~/.local/share/Dynart/Pixee` instead of `~/.pixee`. Your thumbnail cache is
  carried across automatically on first run, and a user theme in the old
  location keeps working. Windows is unchanged. This exists so the Flatpak,
  which is granted the host filesystem, keeps its state to itself instead of
  writing a dot-folder into your real home.
- **"Open with" inside a Flatpak** goes through the desktop's own application
  chooser rather than the configurable program list — in a sandbox those stored
  paths point at host binaries that aren't reachable. Unchanged everywhere else.

### Added

- **App icon** — used for the launcher, the software-centre listing, and the
  window itself on Windows and X11.

## [0.3.0] — 2026-09-15

### Colour adjustment

- **Adjust dock** (`View → Adjust`, or `Edit ▸ Adjust colours…` in the viewer) —
  live sliders for **brightness, contrast, saturation, hue and gamma**, applied
  to the viewer's image as you drag. Unlike rotate / flip / crop these are kept
  as *parameters* rather than baked pixels, so a slider never compounds on its
  own last value, dragging back to zero restores the original exactly, and the
  settings survive a rotation. Double-click a slider's label to reset just that
  one, **Reset all** for the lot, and hold **`B`** to compare against the
  original.
- The preview runs on a screen-resolution proxy, which is what keeps a drag
  responsive: a full 24 MP pass measures 174 ms, the proxy 15 ms. Zooming past
  1:1 falls back to full resolution rather than going soft, and the
  full-resolution pass happens once — when you save.
- Adjustments count as an unsaved edit, so `File → Save`, `Save As…` and the
  navigate-away prompt all cover them. The panel is viewer-only and greys out
  while browsing, since adjusting needs the full-resolution image.

### Histogram

- **Histogram dock** (`View → Histogram`) — RGB (additively blended, so overlaps
  read as the colour they actually make) or luminance, an optional **log scale**
  for when one flat expanse of sky would otherwise squash everything onto the
  axis, and a **clipping readout** showing how much of the image has been pushed
  off each end.
- In the viewer it reads the *same* pixels being painted, so it follows every
  adjustment as you drag rather than lagging a step behind, and it always covers
  the whole image — panning and zooming never reshape it. While browsing it
  follows the file list instead: one image selected reads that file off-thread;
  several, or none, empties the graph rather than leaving the last one up.

### File operations

- **`Del` / `Shift + Del` with the folder tree focused** now deletes the folder
  selected there — to the recycle bin or permanently — with the same
  confirmation and task pipeline as the file list, then steps the selection up
  to the parent.
- **`Ctrl + V` with the folder tree focused** pastes into the folder selected
  there rather than the folder being browsed.

### Interface

- The Metadata, Adjust and Histogram docks share the right-hand column,
  **stacked vertically** so an open histogram and metadata panel are visible at
  the same time. All three fit alongside the image at 1280×720.
- Dark theme: the new panels' labels, spin boxes and drop-downs are themed
  rather than falling back to near-black text on a dark ground.

### Fixed

- Folders now open scrolled to the top. `QListView::setRootIndex` re-roots
  without resetting the scroll offset, so a folder could open part-way down —
  or pinned to its bottom when it was shorter than the previous one.

## [0.2.0] — 2026-08-25

### Metadata

- **Metadata panel** (`View → Metadata`) — a read-only info dock for the focused
  image, updating both as you select thumbnails and as you navigate the viewer.
  Reads off-thread so it never stalls browsing on a network share, and does no
  disk I/O at all while the dock is hidden. Shows dimensions / format / size and
  any **embedded PNG text** — including AI-tool generation data (ComfyUI
  `prompt` / `workflow`, Automatic1111 `parameters`) — in every build; with the
  optional [Exiv2](https://exiv2.org/) backend it adds full **EXIF / IPTC / XMP**
  (camera, exposure, date taken, GPS, and a complete tag dump). Right-click or
  `Ctrl + C` copies the full, un-elided value — handy for lifting a long prompt.
  See [`docs/metadata.md`](docs/metadata.md) to enable Exiv2.

### Editing

- **In-viewer editing** — rotate (`R` / `Shift + R`), flip horizontal / vertical
  (`H` / `V`), and **crop** (`C`, then drag a rectangle — `Enter` applies, `Esc`
  cancels), from the viewer's `Edit ▸` context menu or the keys. Edits apply to
  an in-memory buffer layered over the loaded image, so nothing touches disk
  until you save. Rotate re-encodes the pixels for now; lossless
  orientation-only rotation waits on metadata *write* support.
- **Save** (`File → Save`, `Ctrl + S`) writes the edited pixels back over the
  original after a confirm, warning first when the target format is lossy
  (JPEG / WebP).
- **Save As** (`File → Save As…`, `Ctrl + Shift + S`) exports the focused image —
  the one in the viewer, or a single selected thumbnail — to any folder, name,
  and format. The format list offers only what your Qt build can actually
  **write**, with a quality slider for the lossy ones. With an edit pending it
  writes the edited pixels; with none it converts straight from the file on
  disk. Both run through the task pipeline, so they inherit the side-by-side
  conflict prompt.
- **Unsaved-changes guard** — leaving an edited image via prev / next or by
  closing the viewer prompts to Save, Discard, or Cancel.

### File operations

- **Side-by-side conflict previews** — the Copy / Move conflict prompt now shows
  the two clashing files next to each other (Existing vs Incoming), each with a
  thumbnail and dimensions / size / date, so you pick Skip / Rename / Overwrite
  by eye rather than by path.
- **Thumbnail rekey on move** — moves and renames keep the cached thumbnail; the
  database row is repointed instead of the thumbnail being regenerated. (Copy
  still regenerates: the source row has to stay and the destination needs its
  own.)
- **Batch rename** (`Tools → Batch rename…`) — renames the whole selection at
  once: find & replace, a `{name}` / `{n}` pattern (prefix, suffix and
  zero-padded sequential numbering all fall out of it, with a configurable Start
  / Step), and keep-extension. A live before→after table previews every name and
  flags clashes — two files heading for the same name (blocked) versus a name
  that already exists on disk (allowed; you're prompted per file). Runs through
  the task pipeline for progress and conflict handling.

### Viewer

- Added **125%** and **150%** zoom stops.

### Formats

- **`.jfif` is recognised as JPEG.** Qt's JPEG plugin advertises only
  `jpg`/`jpeg`, but a `.jfif` file is byte-identical to a `.jpg` — some Windows
  download paths and "Save for Web" exporters just pick the other suffix. The
  alias only surfaces when the underlying decoder is actually installed.

### Documentation

- Build instructions for **Debian and derivatives** (Debian 13 Trixie, Ubuntu
  24.04+, Linux Mint 22+), including how to get **WebP** via
  `qt6-image-formats-plugins` and how to build the Qt 6 **AVIF** plugin from
  source (the packaged `qt5-avif-image-plugin` / `kimageformat-plugins` are Qt 5
  and will not load).

### Internal

- All C++ sources moved under `src/`. Build files, assets, and the `tests/`,
  `themes/`, `docs/`, `installer/` and `scripts/` trees stay at the repo root.
- `.gitattributes` pins `*.bat` / `*.cmd` / `*.iss` to CRLF so Windows scripts
  survive a checkout with `core.autocrlf=input`.
- `make-portable.bat` versions its zip (`Pixee-<version>-portable.zip`) and
  auto-enables the Exiv2 backend when `thirdparty\exiv2\` is present.
- Dark-theme styling for the metadata panel and table headers.

## [0.1.0] — 2026-07-31

First versioned build — a pre-release snapshot shared with friends. Everything
below is the feature set as of this tag.

### Browsing

- **Folder browsing** with a multi-drive root and async directory enumeration
  off the GUI thread. `..` always sorts first. On Linux and macOS (single drive)
  the `/` row is hidden — the tree starts at the contents of `/` and Pixee opens
  in your home folder unless a previous session or a command-line image says
  otherwise; other volumes (`/media`, `/mnt`, `/Volumes`) stay reachable by
  browsing.
- **Background re-scan on entry** — entering a folder diffs it against disk in
  the background, so files added or removed by another app appear without a
  manual `F5`.
- **SMB-friendly** — chunked file reads with cooperative abort, off-GUI
  directory enumeration, and no `QFileSystemModel` / `QFileDialog` for the
  browser (both behave poorly on Windows network shares).

### Thumbnails

- **Thumbnail pipeline** — local SQLite cache (WAL), a four-worker decode pool,
  a viewport-driven priority queue (top-left → bottom-right), per-session
  negative caching, and automatic background fill of the rest of the folder once
  the visible cells are done.
- **Refresh thumbnail** context-menu action (for images, and for folders — which
  rebuild their index-image overlay) force-rebuilds a thumbnail from the file's
  current bytes — the escape hatch for one cached while the file was still being
  written (a long export).
- **Folder index thumbnails** — the alphabetically-first image inside each folder
  is auto-picked and overlaid on the folder icon (configurable margin / border /
  vertical offset). The pick uses the same locale-aware, case-insensitive
  ordering as the file list, so the overlay always matches the first cell you see
  on entering the folder — and it stays alphabetical no matter how the list is
  sorted.

### Sorting

- **`View → Sort by`** orders the file list by name, creation date, or
  modification date, ascending or descending (two independent, sticky choices).
  Folders stay grouped ahead of files and always sorted alphabetically A→Z (only
  the files follow the chosen key/direction); `..` stays first regardless. The
  folder tree and the folder index overlay are always name-sorted.

### Viewer

- **Integrated image viewer** — async chunked loading with a cached-thumbnail
  placeholder, fit / 1:1 / discrete zoom (`0.1×`–`8×`), pan with `Space + LMB` or
  middle-drag, 90° rotate, `F11` fullscreen, and a 5-image preload cache for
  instant prev/next.
- **Pixel-art aware** — nearest-neighbor upscaling for images smaller than the
  cell, smooth scaling for downscaling. Transparent images render over a
  configurable checker pattern.

### Formats

- **Format support** for everything Qt's image plugins can decode — JPEG, PNG,
  WebP, GIF, BMP, ICO — plus whatever extra plugins (HEIC, AVIF, PSD via
  `kimageformats`, …) are installed against your Qt build. ICO files pick the
  highest-area, highest-bit-depth sub-image.

### File operations

- **Copy / Cut / Paste / Move / Rename / Delete / New folder**, batched through a
  task pipeline with a modal conflict prompt (Skip / Rename / Overwrite). When a
  batch finishes, the files it added to the current folder are selected and
  scrolled into view (toggle in Settings).

### Settings & languages

- **Settings window** (`Edit → Settings…`) — a non-modal, always-on-top panel
  with searchable settings (type to filter any label), grouped in an icon
  sidebar, Save / Cancel. Currently: *Select added files* and *Language*.
- **Languages** — English plus Hungarian / German / French / Spanish scaffolding;
  pick one in Settings (restart to apply) or follow the OS locale. Untranslated
  strings fall back to English.

### Appearance

- **Themable** — Qt stylesheet (`style.qss`) plus an INI for non-CSS values
  (`style.ini`). User overrides drop in at `~/.pixee/themes/<name>/`. Dark theme
  included.

### Packaging (Windows)

- **Portable build** — `scripts\make-portable.bat` produces a self-contained
  folder + zip (HEIC/AVIF when built from an x64 Native Tools Command Prompt).
- **Installer** — `scripts\build-installer.bat` wraps the portable into
  `dist\Pixee-<ver>-setup.exe` via Inno Setup 6, registering Pixee in Explorer's
  **Open with…** for the bundled image types. Currently **unsigned** (SmartScreen
  warns on first run; Azure code-signing is documented for later).
- **Single-source versioning** — the version lives in one place (`VERSION.txt`)
  and flows to the app (`--version`, Help → About), the `.exe` file-properties
  resource, and the installer.

[0.1.0]: https://github.com/DynartInteractive/Pixee/releases/tag/v0.1.0
