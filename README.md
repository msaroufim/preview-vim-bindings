# Preview and Codex Vim Bindings

Small Hammerspoon config that makes macOS Preview and the Codex app feel more Vim-like, with smooth pixel scrolling.

## What It Does

When Preview is the frontmost app, these bindings are always active:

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

When Codex is the frontmost app:

| Key | Action |
| --- | --- |
| `Esc` | Toggle Codex navigation mode |
| `j` | Smooth scroll down in navigation mode |
| `k` | Smooth scroll up in navigation mode |
| `h` | Smooth scroll left in navigation mode |
| `l` | Smooth scroll right in navigation mode |
| `d` | Smooth half-page down in navigation mode |
| `u` | Smooth half-page up in navigation mode |
| `gg` | Jump to top in navigation mode |
| `G` | Jump to bottom in navigation mode |
| `i` or `a` | Leave Codex navigation mode |

Codex uses a navigation mode because the app does not currently expose the prompt box as a normal macOS text field through Accessibility. Keeping Codex bindings mode-based avoids swallowing normal typing.

The bindings only consume unmodified keys in their active contexts. Shortcuts like `Cmd-Tab`, `Cmd-W`, and `Cmd-F` pass through normally.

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
