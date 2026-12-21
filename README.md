# Omarchy-CMenu

A compact top-left card for closing the focused app and applying column width,
full-width, fullscreen, and center actions. It captures the focused app when
opened so the close button continues to target that app while the card is in
use.

The card is opened through the `open-io.github.zmata535-dev.cmenu` action in Omarchy-HotCorners.
Column width and layout actions use the Hyprland scrolling layout dispatchers.

Install this directory as `~/.config/omarchy/plugins/io.github.zmata535-dev.cmenu` and add
`{"id":"io.github.zmata535-dev.cmenu"}` to the `plugins` array in
`~/.config/omarchy/shell.json`.
