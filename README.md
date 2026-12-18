







<p align="center"><img alt="Mabox Noctalia CE logo" src="docs/mabox-logo.png" width="128" /> <img alt="Mabox Noctalia CE logo" src="docs/logo.png" width="128" /></p>

<h1 align="center"><a href="https://musqz.github.io/mabox-noctalia-ce/intro.html">mabox-noctalia-ce</a></h1>

<h3 align="center">Noctalia session on labwc for Mabox Linux Community Edition.</h3>

<h3 align="center">Available from Mabox repo.</h3>

<h4 align="center">Work in progress: features, keys and docs change. Expect bugs.</h4>


## Hardware

Tested on an Intel Core i7-12700T, 32 GB RAM, Intel UHD 770. Recommended: 4 or more cores, 8 GB RAM or more and GPU acceleration through Mesa. Screen: 1920×1080 or larger. On 2 cores and 4 GB RAM (tested on a Medion E6412T) it runs slow and some panels fail.

## Install

Needs Mabox Linux and `noctalia` 5.5 or newer (repo `[maboxlinux]`).

```sh
sudo pacman -S mabox-noctalia-ce
```
- The package installs the core only. Panels and keybinds that need an optional app do nothing until it is installed.
- Install the full set:

```sh
sudo pacman -S --needed pipewire wireplumber python-pillow gifski wl-clipboard \
  mabox-snapshot mabox-persistence-usb fittsmon fittsmon-wl-gui skippy-wl tabdock jumpapp-ng \
  pcmanfm-qt kimageformats wl-screenrec labwc-menu-generator-git luciole-git umbriel-git pix
```

- Git is the latest. Use git for latest features and fixes. `./install.sh` installs the full set itself.

From git:

```sh
git clone https://github.com/musqz/mabox-noctalia-ce
cd mabox-noctalia-ce
./install.sh
```

- Installs the missing packages and builds `mabox-noctalia-ce`.
- Skips packages you already have; rebuilds `mabox-noctalia-ce` on every run.
- Ends with a `[done]` / `[skip]` / `[todo]` summary.
- Config lives in `~/.config/mabox-noctalia-ce/`. Other sessions are not touched.

Coming from Mabox Openbox on the same account? After the install:

- The Mabox todo lists and the CE Todo panel use the same files in `~/.todo`: a task added in one shows in the other. There is nothing to sync.
- Copy the rest of the Mabox todo setup once. Run `--dry-run` first to see what it would do:

```sh
mb-import-openbox --dry-run
mb-import-openbox
```

- Details: [manual](https://musqz.github.io/mabox-noctalia-ce/guide.html#import-from-mabox-openbox).

## Second session: Umbriel CE

Try the same desktop on the Umbriel compositor. Experimental.

```sh
sudo pacman -S umbriel-git
```

- Log out and pick *Umbriel CE* at the login screen. *Noctalia CE* stays the default.
- Details: [docs/umbriel.md](docs/umbriel.md).

## Update

Repo install: `sudo pacman -Syu`.

Git install:

```sh
cd mabox-noctalia-ce
git pull
./install.sh
```

- Run each `meld` line listed under `[todo]` and merge what you want.
- Apply the merged config: `labwc --reconfigure`.
- Log out and back in after changes to `environment` or the plugins.

## Remove

Repo install: `sudo pacman -R mabox-noctalia-ce`.

Git install:

```sh
./install.sh --uninstall
rm -rf ~/.config/mabox-noctalia-ce
```

`--uninstall` removes the package and the packages the script installed.

## Docs

- [docs/guide.md](docs/guide.md): configs, system info, bar, menu, capture, wallpaper, power.
- [docs/keys.md](docs/keys.md): hotkeys and the Keys panel.
- [docs/tools.md](docs/tools.md): panels, desktop widgets, music and scripts.
- [docs/snapshot.md](docs/snapshot.md): build an ISO, then USB or VM.
- [docs/bars.md](docs/bars.md): switch bars on and off, set their length and start from shipped bars.
- [docs/music.md](docs/music.md): music panel, playlists and media keys.
- [docs/umbriel.md](docs/umbriel.md): the Umbriel CE session.
- [docs/technical/](docs/technical/): files, paths, commands and config files.

## Screenshots

<table>
<tr>
<td><a href="docs/desktop-2.png"><img alt="Noctalia CE desktop, second view" src="docs/desktop-2.png" width="420" /></a></td>
<td><a href="docs/desktop-recolor-3.png"><img alt="Noctalia CE desktop with the Colors window and the Recolor panel" src="docs/desktop-recolor-3.png" width="420" /></a></td>
</tr>
</table>

<table>
<tr>
<td><a href="docs/desktop-bars-opacity.png"><img alt="Noctalia CE desktop with the Bars panel and the size and opacity steppers of a bar" src="docs/desktop-bars-opacity.png" width="420" /></a></td>
<td><a href="docs/desktop-places-2.png"><img alt="Noctalia CE desktop with the Places panel showing image thumbnails next to gThumb" src="docs/desktop-places-2.png" width="420" /></a></td>
</tr>
</table>

<table>
<tr>
<td><a href="docs/desktop-music-2.png"><img alt="Noctalia CE desktop with the Music panel and a radio stream playing, light theme" src="docs/desktop-music-2.png" width="420" /></a></td>
<td><a href="docs/desktop-wallgen.png"><img alt="Noctalia CE desktop with the Wallgen panel open" src="docs/desktop-wallgen.png" width="420" /></a></td>
</tr>
</table>
