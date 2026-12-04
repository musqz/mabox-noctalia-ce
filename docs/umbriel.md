# Umbriel CE

The same desktop on the Umbriel compositor, a second session to try. Umbriel is new: expect rough edges.

1. Install `umbriel-git` from the Mabox repo: `sudo pacman -S umbriel-git`.
2. Log out.
3. Choose *Umbriel CE* at the login screen. *Noctalia CE* stays the labwc session.

Bar, panels, widgets and autostart are the same. The keys are Umbriel's own, plus the CE keys that Umbriel leaves free. Press `W-A-k` for the list.

## Keys

| Key | Does |
|---|---|
| `W-1` … `W-9` | Go to a workspace. Press the same key again to go back |
| `W-A-1` … `W-A-6` | Place the window: left, right or a quarter |
| `W-KP_1` … `W-KP_9` | Place the window on the numpad grid, `5` maximizes |
| `W-A-7` | Maximize |
| `W-A-8` | Window to the next monitor |
| `W-A-t` | Switch the workspace between stacking and tiling |
| `W-t` | Terminal |
| `W-S-t` | Float or tile the window (tiling only) |
| `W-A-k` | Keys panel |

Stacking is the default: windows float and have a title bar. In tiling the Umbriel keys (`W-h/j/k/l` focus, `W-S-Left/Right` move) apply.

## Own keys

Add keys in `~/.config/mabox-noctalia-ce/umbriel-user.toml`:

```toml
[keybinds]
"Mod+Alt+J" = { action = "spawn geany", repeat = false }
```

They show in the Keys panel and stay after the next login. Do not edit `umbriel.toml` in the same folder: it is rebuilt at every login.

Not in Umbriel CE: skippy-wl and `mb-tile`.
