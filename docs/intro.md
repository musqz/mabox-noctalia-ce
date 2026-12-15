# Mabox Noctalia CE

Mabox Noctalia CE is a labwc session for Mabox Linux with the Noctalia shell: a bar, a launcher and panels for the Mabox tools.

<table>
<tr>
<td><a href="desktop-session.png"><img src="desktop-session.png" alt="The desktop with the session menu, the system info widget, the hotkey widget and polaroids"></a></td>
<td><a href="desktop-music-2.png"><img src="desktop-music-2.png" alt="The desktop with the Music panel"></a></td>
</tr>
<tr>
<td><a href="desktop-recolor-3.png"><img src="desktop-recolor-3.png" alt="The desktop with the Recolor panel"></a></td>
<td><a href="desktop-places-2.png"><img src="desktop-places-2.png" alt="The desktop with the Configs, System and Places panels"></a></td>
</tr>
</table>

- [Guide](guide.md): configs, system info, bar, theme, root menu, wallpaper and power.
- [Keys](keys.md): the hotkeys and how to change them.
- [Bars](bars.md): switch bars on and off, set their length, start from five shipped looks.
- [Install apps](install.md): the app installer panel.
- [Music](music.md): the music panel and playlists.
- [Places](places.md): the Places panel, and how it works with Luciole.
- [Screenshots](capture.md): screenshots, recording with pause, and interval shots.
- [Sessions](sessions.md): save the open applications and switch between sessions.
- [Tools](tools.md): panels, desktop widgets and scripts.
- [Umbriel CE](umbriel.md): the same desktop on the Umbriel compositor, a second session to try.
- [Custom plugins](custom-plugins.md): plugins from users, starting with Ripper.
- [External tools](external-tools.md): jumpapp-ng, skippy-wl, fittsmon-wl and tabdock.
- [Snapshot ISO](snapshot.md): build an ISO of your system, then USB or VM.

## Hardware

Tested on an Intel Core i7-12700T, 32 GB RAM, Intel UHD 770. Recommended: 4 or more cores, 8 GB RAM or more and GPU acceleration through Mesa. Screen: 1920×1080 or larger. On 2 cores and 4 GB RAM (tested on a Medion E6412T) it runs slow and some panels fail.

## About this project

Mabox Noctalia CE is a hobby project. It builds on the work of Daniel, the developer of Mabox Linux.

It started with a simple idea: take the Mabox tools and bring them to Noctalia. I chose to stay close to Noctalia and use what it already offers.

CE uses neither jgmenu nor conky. Daniel is working on his own Mabox Noctalia session with conky and jgmenu. He has the structure of Mabox in his head, so he can do that part much better than I can. I do not want to duplicate his work. I follow it, react to it and translate it to Wayland and Noctalia.

I build CE with AI help (Claude Code). I started out curious whether it could work, and it turned out to be a good way to make a lot of small tools in a short time. I read and try every change myself before it is merged, and I stay responsible for what ends up in the repo. If something looks off, open an issue.

**Status:** the project has only just begun and is experimental. Things will change, and some parts may break.

Commands, paths and config files are in the [technical docs](https://github.com/musqz/mabox-noctalia-ce/tree/main/docs/technical) on GitHub.

Source and issues: [github.com/musqz/mabox-noctalia-ce](https://github.com/musqz/mabox-noctalia-ce). Every page has an edit link at the top right.
