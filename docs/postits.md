# Post-its

Small windows on the desktop that show a note, a todo list or the agenda. Click in a note to type.

<p align="center"><a href="img/postits.png"><img src="img/thumb/postits.png" alt="Post-its on the desktop: notes, a todo filter and the agenda, with the Todo panel and the Notes panel open"></a></p>

| Key | Tool |
|---|---|
| `W-A-y` | show the post-its above windows; press again to close them |

`mb-postits` has no autostart. Options, for a terminal:

| Option | Effect |
|---|---|
| `--front` | show the post-its above windows (without it: on the desktop, under windows; `W-A-y` uses it) |
| `--tasks LIST` | add a post-it with the open tasks of `~/.todo/LIST.txt` |
| `--agenda` | add a post-it with the next events from `~/caldir` |
| `--demo` | show three example post-its (fake link and image); run again to close them, or use *Toggle demo post-its* in the menu of the close button. Your notes stay untouched |

Lists and the agenda switched on in `~/.config/mabox-noctalia-ce/postits.conf` open with `W-A-y` too. One line each: `tasks LIST FILTER` or `agenda`. FILTER is `all`, `overdue`, `today`, `tomorrow`, `week`, `later` or `nodate`. Changes show within a second while the post-its run.

## Notes

<p align="center"><a href="img/notes-editor.png"><img src="img/thumb/notes-editor.png" alt="Notes panel with a new note" style="margin: 8px"></a> <a href="img/notes-select.png"><img src="img/thumb/notes-select.png" alt="Notes panel with the desktop switches" style="margin: 8px"></a></p>

1. Open the pinned Notes panel (`C-W-n`), or click the bin icon at the bottom left of the Notes panel (`W-n`).
2. Turn on the switch of a note, or click the small dot under a colour to put all notes of that colour on the desktop. The dot becomes a bar; click it to take them off.

In the Notes panel (`W-n`, and pinned), the icons at the bottom left switch on three extras. The bin shows a check box on every note and a bar with *All*, *None*, move buttons and the delete button (click it twice). The palette icon shows the same check boxes and all nine colours in the colour row: big dots are colours in use, small dots are unused. Click a dot to colour every ticked note; the cross removes the colour. The up/down icon shows an arrow pair on every note. With all three off a note row has only its title; the copy button shows in the Notes panel (`W-n`) and the desktop switch in the pinned panel or in select mode.

The post-it opens within a second; its title bar has the colour of the note. Turn the switch off to remove it. The body is saved after a short pause and when you click away.

## Tasks

1. Open the Todo panel and pick a list.
2. Click a filter button (*By date*, *Today only*, *Next 7 days* ...) once to show it.
3. Click it again to put it on the desktop; a note icon appears next to it.
4. Click it a third time to take it off the desktop. The filter stays on.

Each filter on the desktop is its own post-it.

- Tick the box to mark a task done. It stays in the list, struck through; untick to reopen it.
- Click the task text to open the Todo panel.
- The title bar has the colour of the filter; for *By date* it is the due colour of the most urgent task.

## Images

- Drag an image file from the file manager onto a note post-it.
- The note gets a `![](path)` line and the post-it shows a thumbnail under it.
- Click the line or the thumbnail to open the image. To edit the line, move into it with the arrow keys. The program is set in the Configs panel, *Post-its*, *Image opens in* (Default, Pix, Luciole).
- Delete the line to remove the image. The file itself is not touched.

## Formatting

<p align="center"><a href="img/postit-formatting.png"><img src="img/thumb/postit-formatting.png" alt="A post-it with headings, bold, italic, code, a quote, lists, links and an image thumbnail"></a></p>

- Markdown in a note is styled on the post-it: `# headings`, `**bold**`, `*italic*`, `~~strike~~`, `` `code` ``, fenced code blocks (```` ``` ````), `> quotes`, `- lists` and links.
- The markers stay in the text, dimmed.
- Ctrl+click a link to open it.

## Using notes

<p align="center"><a href="img/postits-desktop.png"><img src="img/thumb/postits-desktop.png" alt="A large formatted post-it and a small blue one on the desktop, with the settings menu open top right"></a></p>

1. Click **⚙** in the top right corner, then **New post-it…**.
2. Type a name, pick a colour, press Enter.
3. Click in the post-it and type. It is saved on its own.
4. Take it off with `✕`. The note stays in the Notes panel (`W-n`).

Ideas:

- **Reminder:** a small post-it with the thing for today, in a colour that stands out.
- **Cheat sheet:** a code block with a command you keep forgetting, next to your terminal.
- **Links:** a post-it with the forum and the pages you read every day. Ctrl+click opens them.
- **Reference picture:** drag an image onto a post-it and keep it in sight while you work.
- **Colours as topics:** one colour for work, one for home, one for ideas. *Colour all* and the colour dots in the Notes panel switch a whole topic on or off.
- **Scratch note:** a post-it named *Testing* for text you paste and throw away. *Delete N notes…* cleans up.

## Agenda

1. Open the Configs panel and unfold *Post-its*.
2. Turn **Agenda** on to show it, off to hide it.

- Shows the next events of your calendar for the coming 30 days, repeats included.
- The title bar has the day colour of the nearest event.

## Settings menu

Click **⚙** next to the **✕** in the top right corner of the first post-it's monitor.

<p align="center"><a href="img/postits-menu.png"><img src="img/postits-menu.png" alt="The settings menu with New post-it, Colour all, Size all, Text bigger, Text smaller, Toggle Notes, Remove all from screen and Delete notes" width="275"></a></p>

- **New post-it…** asks for a name and a colour, then opens an empty note. Enter creates it, Esc cancels.
- **Colour all** sets one colour on every note post-it.
- **Size all**, **Text bigger**, **Text smaller** change every post-it.
- **Toggle Notes** opens or closes the pinned Notes panel.
- **Remove all from screen** takes every post-it off the desktop; the notes stay in Notes.
- **Delete N notes…** → *Yes, delete* removes those note files for good.

Right-click a note's title strip for **Colour** and **Delete note…** on that one post-it.

## Window

- Drag the title strip to move.
- Right-click the title strip for the size (Small, Medium, Large), the text size and the close entries.
- `–` hides the post-it until the next start. `✕` (or *Remove from screen*) switches a note off for good; the note stays in Notes.
- Position, size and text size are saved in `~/.local/state/mb-postits/layout.json`.
