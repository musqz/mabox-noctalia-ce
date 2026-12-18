# Install apps

Open the panel with `W-i`, the root menu or a right-click on the launcher button.

<p align="center"><a href="img/install-apps.png"><img src="img/thumb/install-apps.png" alt="Install apps panel"></a></p>

- Type in the filter to search by name, package or description.
- Click *Install*. A terminal opens with `sudo pacman -S --needed`: enter your password and confirm. The panel closes; it reopens when you close the terminal.
- The row shows *installed* when pacman reports the package.

Notes:
- Pacman repos only. No AUR, Flatpak or Snap.
- Edit the list in `/usr/share/mabox-noctalia-ce/install.csv`: `category,package,name,description`.

## Full package set

`pacman -S mabox-noctalia-ce` installs the core only. Install the optional apps once:

```sh
sudo pacman -S --needed pipewire wireplumber python-pillow gifski wl-clipboard \
  mabox-snapshot mabox-persistence-usb fittsmon fittsmon-wl-gui skippy-wl tabdock jumpapp-ng \
  pcmanfm-qt kimageformats wl-screenrec labwc-menu-generator-git luciole-git umbriel-git pix
```

- `./install.sh` from git installs the same set.
- The panel above lists general apps only, not these.
