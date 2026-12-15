# Bars

The bar is the strip with the launcher, workspaces, tray and clock. The Bars panel lists every bar, switches each one on or off and sets its length.

<p align="center"><a href="img/bars.png"><img src="img/bars.png" alt="The Bars panel with the new bar row and three bars, Floating island running"></a></p>

| Open | |
|---|---|
| launcher | `/bars` |
| root menu | *Bars* |
| Configs panel | the bars button on the `bar.toml` row |

## Switch bars on and off

1. Open the Bars panel.
2. Press the switch on a bar. A bar that is on shows **RUNNING**.

- Switch on as many bars as you like, or none.
- Bars on the same edge lie on top of each other.
- The small screen at the top of the list shows where the bars that are on sit.
- Panels that hang on a bar, such as the control center and the Capture panel, hang on a bar that is on. Switch that bar off and they move to the next bar that is on. The choice is *Anchor Bar* in the Noctalia settings under Panels.

## The shipped bars

Five bars come with the session, all off. They have your buttons with another shape:

- **Floating island**: a solid rounded bar, shorter than the screen.
- **Full width**: a solid flat bar over the whole edge.
- **Transparent round**: no bar background, round buttons.
- **Side bar**: vertical bar on the left, running apps in the middle.
- **Transparent outline**: no bar background, buttons with a border line.

You cannot rename or delete these. To change one, copy it and change the copy.

## Length

Type a number from 10 to 100 in the **Length** field and press Enter. 100 is the whole edge of the screen, 80 leaves 10 percent free at both ends.

## Add, copy, rename and delete

- **New bar**: type a name, choose the edge, press **Add bar**. The new bar is a copy of the first bar.
- The copy button makes a copy of a bar.
- The pencil renames a bar.
- The trash button deletes a bar. Press it twice.

## Change a bar

The gear button on a bar opens Noctalia's bar settings: colors, shape and buttons. Buttons of the first bar are also in the Configs panel, see [Change a bar button](guide.md#change-a-bar-button).

## Transparent bar

Panels that hang on a bar follow its transparency. With a transparent bar they are transparent too.

To keep the panels solid: switch *Solid panels* on, at the top of the Bars panel or in the *Solid panels* card of *Configs*. It covers the Launcher, Clipboard, Control Center, Wallpaper and Session panels and the Mabox panels. The card shows only while a bar is transparent. The change applies the next time a panel opens. With a solid bar the setting rests and the panels are as before; it works again as soon as a transparent bar is on.

<p align="center"><img src="img/solid-panels.png" alt="Solid panels card in the Configs panel with the switch on" width="240"></p>

## Size of a bar

The adjustments button on a bar (tooltip *Size of the bar, icons and text*) opens five steppers: *Size* (thickness of the bar in pixels), *Icons* (icons, spacing and base text), *Text* (text only), *Corners* (the radius of all four corners together) and *Opacity* (the background of the bar: 100% solid, 0% transparent). `<` and `>` change a value at once; a bar that is on shows the change. The picture of the bar stays as it was: press its refresh button for a new one. *Reset* goes back to the shipped look of the bar.

## Pictures

Each bar shows its left, middle and right part. Press the refresh button on a bar that is on to take a new picture. Bars on the same edge show the same picture: switch one on, take the picture, then the next.
