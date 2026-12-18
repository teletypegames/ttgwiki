# assets_src

The game's pictures as indexed `.aseprite` files, one file a label: the sources WarpEngine Paint exports into
`gfx/<label>.bin` or `.c` (linear 8-bit pixels) and the `.pal` next to it. Edit them in the WarpEngine Toolbox's Paint (or Aseprite/LibreSprite), then export
(*Export All Sprites*, or `warpengine-paint export`). `warpengine-paint check` tells whether every export is
up to date.
