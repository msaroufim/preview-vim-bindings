# Preview Vim Bindings

Small Hammerspoon config that makes macOS Preview feel more Vim-like for PDF/image reading, with smooth pixel scrolling.

## What It Does

When Preview is the frontmost app:

| Key | Action |
| --- | --- |
| `j` | Smooth scroll down |
| `k` | Smooth scroll up |
| `h` | Smooth scroll left |
| `l` | Smooth scroll right |
| `d` | Smooth half-page down |
| `u` | Smooth half-page up |
| `gg` | Jump to top |
| `G` | Jump to bottom |
| `Cmd-Alt-Ctrl-R` | Reload Hammerspoon config |

The bindings only consume unmodified keys in Preview. Shortcuts like `Cmd-Tab`, `Cmd-W`, `Cmd-F`, and typing into Preview search/text fields pass through normally.

## Install

1. Install Hammerspoon:

   ```sh
   brew install --cask hammerspoon
   ```

2. Copy the config:

   ```sh
   mkdir -p ~/.hammerspoon
   cp init.lua ~/.hammerspoon/init.lua
   ```

   Or run the included installer, which backs up an existing config first:

   ```sh
   ./install.sh
   ```

3. Start Hammerspoon:

   ```sh
   open -a Hammerspoon
   ```

4. Grant macOS permission when prompted:

   `System Settings -> Privacy & Security -> Accessibility -> Hammerspoon`

5. Reload after permission is granted:

   ```sh
   hs -c 'hs.reload()'
   ```

## Tuning

Edit these values near the top of `init.lua`:

```lua
local scroll = {
  linePixels = 56,
  halfPagePixels = 420,
  horizontalPixels = 80,
  lineSteps = 4,
  pageSteps = 18,
  stepDelay = 0.006,
  downSign = -1,
}
```

Useful adjustments:

- Increase `linePixels` for faster `j`/`k`.
- Increase `halfPagePixels` for larger `d`/`u` jumps.
- Increase `lineSteps` or `pageSteps` for smoother movement.
- Increase `stepDelay` for slower animation.
- Change `downSign` to `1` if scrolling feels inverted on a specific setup.

After editing, reload with `Cmd-Alt-Ctrl-R` or:

```sh
hs -c 'hs.reload()'
```

## Troubleshooting

If keys do nothing:

```sh
hs -c 'return hs.accessibilityState(), hs.eventtap.isSecureInputEnabled()'
```

Expected:

```text
true    false
```

If Accessibility is `false`, grant Hammerspoon permission in System Settings. If secure input is `true`, another app is temporarily blocking keyboard event taps; password fields and some security tools can do this.

To stop the bindings:

```sh
osascript -e 'quit app "Hammerspoon"'
```

To uninstall:

```sh
rm ~/.hammerspoon/init.lua
osascript -e 'quit app "Hammerspoon"'
```
