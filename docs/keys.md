# Keys

Binds live in `rc.xml`. Edit it, then reload with `C-S-r`.

`W-k` opens the hotkey list: search, Basics or All, play button runs a bind's command. The search looks through all binds and the hotkeys of every application (shown as *Firefox · Tabs* and so on); with an application picked in the list it searches only that application. `/keys` in the launcher searches the binds and runs the one you pick.

In the Umbriel CE session the panel lists the Umbriel keys and opens with `W-A-k`: see [Umbriel CE](umbriel.md).

<p align="center"><a href="img/keys.png"><img src="img/thumb/keys.png" alt="Hotkey list"></a></p>

The list on the left filters the binds: *Panels*, *Mabox tools*, *Windows*, *Apps*, then the hotkeys of each installed application (Firefox, Geany, GIMP, Inkscape, ...). The panel always opens on *All binds* with the search focused.

Edit `lists/keys-profiles.csv` (`name,kind,source[,app ids]`) to add or reorder entries. An app entry shows only when its command is installed. App lists are `lists/appkeys/NAME.csv` (`section,keys,description`); Geany, Kitty, Yazi and Double Commander also read their own config.

`W-A-h` opens `/hist` and `W-A-e` opens `/es` in the launcher. Enter types the shell history line or the Espanso replacement text into the previous window (no Enter key). Snippets with variables (`{{...}}`) are listed only.

The first `/es` row, *Manage snippets*, opens a panel to add, edit and delete snippets. They are saved in `~/.config/espanso/match/mabox.yml` (backup: `mabox.yml.bak`); other Espanso files are not touched.

<p align="center"><a href="img/espanso.png"><img src="img/thumb/espanso.png" alt="The /es launcher with the snippets list"></a></p>

<div class="keys">

| Key | Action |
|---|---|
| `W-k` | hotkey list |
| `S-W-a` | AI agents panel |
| `W-A-k` | show the fittsmon zone commands on each monitor (press again to hide) |
| `W-A-y` | show or hide the post-its |
| `W-space` | launcher |
| `W-s` | control center |
| `W-,` | noctalia settings |
| `W-x` | session menu |
| `W-l` | lock screen |
| `W-=` | wallpaper panel |
| `C-A-a` | random wallpaper |
| `W-A-a` | wallpaper slideshow on/off |
| `W-S-c` | caffeine (no idle) |
| `W-A-d` | show or hide desktop widgets |
| `W-t` | terminal |
| `F12` | quake terminal, right half |
| `C-grave` | quake terminal, left half |
| `W-h` | btop |
| `W-S-r` | record region / stop |
| `C-S-a` | screenshot |
| `C-Insert` | open last screenshot |
| `C-W-c` | pinned configs window |
| `W-c` | colors panel |
| `W-n` | notes |
| `C-W-n` | pinned notes window |
| `W-y` | todo |
| `W-i` | install apps |
| `W-p` | places |
| `C-W-p` | pinned places window |
| `A-F1` | sessions panel |
| `W-A-s` | status |
| `C-W-s` | pinned status window |
| `A-Space` | root menu |
| `C-S-r` | reload labwc |

Windows:

| Key | Action |
|---|---|
| `W-Tab` | skippy-wl window switcher |
| `W-q` | close |
| `W-b` | hide or show the window title bar and border (press again to cycle) |
| `W-A-1` … `W-A-6` | snap to an edge or corner |
| `W-A-7` | maximize |
| `W-A-8` | move the window to the other monitor |
| `W-A-t` | pick up to 4 windows and tile them on one monitor |
| `A-2` … `A-4` | tile the last 2 to 4 windows you used; the monitor is set in Configs, *Tiling* |
| `W-KP_1` … `W-KP_9` | snap to a 3x3 area (keypad layout); press again to step through the sizes |
| drag to an edge | release at a screen edge: half of the screen, the top edge maximizes; at a corner: a quarter |
| `W-drag` | move a window; keep W held on release to snap to the quarter under the pointer |
| `W-1` … `W-4` | go to workspace; again = back to the previous one |
| `W-S-1`, `W-S-2` | send window to previous, next workspace |
| `W-A-r` | capture |

<p align="center"><img src="img/snap-keys.png" alt="The nine W-KP snap keys and their sizes" width="420"></p>

<p align="center"><img src="img/snap-drag.png" alt="Drag to a screen edge or corner, or hold W and drop on a quarter" width="420"></p>

Panel keys (Keys, Snippets, Configs, Colors, Status, Capture, Reset, Notes; not in the pinned windows). Click the panel once first.

| Key | Action |
|---|---|
| `A-Up`, `A-Down`, `A-Left`, `A-Right` | move the cursor |
| `A-S-Up`, `A-S-Down` | move 5 rows (not in Notes) |
| `A-Enter` | activate |
| `A-s` | clear the cursor, back to the search field |
| `A-q` | close the panel |

</div>
