# Theming

Each theme is a folder under `themes/`:

```
themes/dark/
├── icons/         # back / file / folder / image-* placeholders
├── images/        # branch arrows etc.
├── style.qss      # Qt stylesheet
└── style.ini      # extra colours / sizes (checker pattern, index-thumbnail margin, ...)
```

Drop a folder at `<data dir>/themes/<name>/` to override the bundled assets without rebuilding, where `<data dir>` is `~/.local/share/Dynart/Pixee` on Linux and `%LOCALAPPDATA%\Dynart\Pixee` on Windows. (Pixee also still reads `~/.pixee/themes/`, so a theme from an older version keeps working on either platform.) Anything missing from the user theme falls through to the embedded defaults.
