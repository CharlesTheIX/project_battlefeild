# Project Battlefield

Project Battlefield is a Zig application built on raylib. The current app is a
small isometric-grid prototype with camera controls, input tracking, embedded
assets, dice utilities, and an optional developer overlay.

## Build and run

The project requires Zig 0.17.1 or later and fetches raylib through
`raylib-zig`.

```sh
zig build
zig build run
```

In the test app, press `Q` to toggle the message box. Press `Enter` to reveal
the current page immediately while it is typing, then press `Enter` again to
advance or close the box after the last page.
Message box text appears one UTF-8 character at a time. Set
`characters_per_second` when initializing the box or change the field later;
the default is 30 and zero pauses typing.

## Application flow

`src/main.zig` creates an `AppCtx` using the process arena allocator, then
initializes the `App`, parses arguments, loads raylib resources, and enters the
update/draw loop. `App.deinit` releases app resources and closes the audio
device and window when the loop ends.

The main `App` owns a `Map`, `Dice`, `Camera`, and `InputHandler`, plus the
developer overlay and optional custom font. `AppCtx` carries the allocator,
I/O handles, output writer, environment map, and shutdown flag.

## Main structs and utilities

- **`Camera`** (`src/lib/camera.zig`) wraps a raylib `Camera2D` and tracks
  movement, rotation, zoom, state, and map snapping. Its internal
  `CameraMovement`, `CameraRotation`, and `CameraZoom` structs hold the
  respective targets, speeds, interpolation settings, and input toggles.
- **`Map`** (`src/lib/map.zig`) loads grid dimensions and `init_tile_focus`
  from embedded map metadata and draws classic 2:1 diamond grid lines
  (tile width 32). `tileToWorld` projects grid coordinates into world space,
  with the grid's bounding box starting at world `(0,0)`, independent of window
  size. Before the camera transform, the grid's top touches `y=0` and its left
  touches `x=0`. The tile under the mouse is highlighted, accounting for camera
  movement, zoom, and rotation.
- **`Player`** (`src/lib/player_comps/player.zig`) is a one-tile footprint
  spawned at `init_tile_focus`. Its position and destination are stored in tile
  coordinates, so drawing and movement follow the map's projection.
- **`Sprite`** (`src/lib/sprite.zig`) is drawn on a tile next to the initial
  focus, with its bottom center anchored to the tile center.
- **`MiniMap`** (`src/lib/map_comps/mini_map.zig`) displays the entire map in
  an aspect-preserving 240x180 panel at the bottom right by default. Its `size`,
  `pad`, and `placement` fields configure the panel (Left also anchors at the
  bottom). The orange camera quadrilateral tracks movement, zoom, and rotation.
  Left-click the map preview to smoothly recenter the camera, or hold and drag
  to move it continuously. Drags are clamped to the preview's edges; padding
  cannot start a drag.
  It uses the current `Map` renderer and recalculates its layout every update,
  so resizing and `Map.load` changes need no separate minimap reload or resources.
  `Map.load` applies the loaded dimensions, initial focus, and map type; call
  `Camera.load` too when the camera should reset to the loaded initial focus.
- **`MainHub`** (`src/lib/main_hub.zig`) has a sidebar button and an `M`
  shortcut that toggle a buildings panel next to the sidebar. The panel remains
  open when resized and offers 1x1, 3x3, and 3x5 building footprints.
- **`Building` / `BuildingType`** (`src/lib/map_comps/buildings.zig`) describe
  tagged building variants, their grid positions, and rotated footprints.
- **`InputHandler`** (`src/lib/input_handler.zig`) updates `Mouse` and
  `Keyboard` state. Both use a hash map keyed by a finite enum and store an
  incrementing press ID, which supports querying the most recently pressed
  input.
- **`Dice` / `DiceType`** (`src/lib/dice.zig`) roll a requested count of
  raylib-randomized dice and store the results in an allocator-owned byte
  slice.
- **`Timer`** (`src/lib/timer.zig`) tracks stopped, running, paused, and
  finished states using elapsed seconds.
- **`Draw`** (`src/lib/draw.zig`) contains text and embedded-image drawing
  helpers. `utils.zig` provides font loading and text measurement, scroll
  inversion, vector rotation, sentinel-slice conversion, and writer output.
- **`AssetImage` / `AssetData`** (`src/lib/assets.zig`) resolve embedded image
  bytes and image metadata. `assets.zig` embeds the placeholder image, its
  metadata text, and JetBrains font at build time.
- **`Dev`** (`src/_dev/root.zig`) supplies an overlay with FPS, input, camera,
  and map screens. `Left Ctrl+D` opens it; `Left Ctrl+0` through `Left Ctrl+9`
  select a screen while it is open, and `Escape` closes it.

## Behaviour and quirks

- On load, the camera's screen offset is set to the window center and its
  position starts at the center of `init_tile_focus`, a zero-based tile index
  from the grid's top corner. Thus `0,0` centers the first tile, not the entire
  grid. This camera shift moves the grid away from its untransformed screen-edge
  alignment. Resizing keeps the current camera position centered without moving
  the world geometry.
- Camera state defaults to **Free**. **Fixed** does not process zoom, movement,
  or rotation inputs, but still interpolates minimap recentering.
- Rotation is updated only in **Free** state when `snap_to_map` is `false`.
  In **Follow**, rotation is not updated.
- With `snap_to_map` enabled in **Free** or **Follow**, the center of the
  viewport outside the Main Hub is constrained to the isometric grid plus a
  five-tile margin on each grid axis. This keeps all corners reachable; the
  rest of the viewport can show more than five tiles beyond the grid.
  Orthographic maps instead clamp the visible viewport to the grid rectangle,
  without extra tile margins. If the viewport is larger than the grid on an
  axis, the grid is centered on that axis. Both modes account for the Main Hub
  width and placement. Movement can continue along an edge when the other
  axis reaches its limit. Rotation is skipped in **Free** while snapping is
  enabled.
- **Follow** zooms and interpolates toward the optional target. The current app
  passes no target, leaving Follow without an externally supplied destination.
  A minimap recenter takes precedence until it completes, then following resumes.
- Middle mouse pans; WASD or arrow keys move the camera; Shift makes keyboard
  movement faster and changes horizontal wheel input to zoom. Alt plus wheel
  rotates. Brackets rotate and `=` / `-` adjust zoom. Mouse and keyboard
  camera movement, rotation, and zoom interpolate smoothly; zoom is clamped
  to 1–10.
- Left-click the green player to select it (yellow); left-click elsewhere on
  the map to deselect it. A pending right-click destination continues updating
  until reached, even while unselected; new movement commands require selection.
  While selected, WASD/arrow keys
  control the player instead of panning the camera. Right-click the map to
  move the selected player to that location. UI clicks are ignored; player
  controls pause during building placement, developer overlays, or loss of focus.
  `Player.update_from_keyboard` and `update_from_click` independently enable
  either input method; both default to enabled. Keyboard movement replaces a
  pending right-click command.
- Use `Player.setMovementMode` to choose `CardinalFree` (default, continuous
  four-direction movement), `CardinalTiled` (whole-tile four-direction steps),
  or `EightDirectionalFree` (continuous eight-direction movement). Cardinal
  keyboard input gives the horizontal axis priority if both axes are pressed.
  In isometric maps these directions follow the projected tile axes, not
  screen axes. Speed defaults to four tiles per second; diagonal free movement
  is normalized in tile space. Tiled keyboard movement steps immediately and
  repeats while held. Switching to tiled mode snaps to the nearest tile.
  Right-click routes move along the tile X axis, then Y, or along a tile-space
  diagonal followed by an axis in eight-direction mode. The whole footprint
  stays within the map. Routes currently ignore buildings and do not perform
  pathfinding; `requestMovement` is the destination-command entry point for
  future waypoint/pathfinding support. Call `Player.load` after reloading a map
  to reset its spawn and selection.
- Left-click a tile to select it, or drag at least 4 screen pixels to select
  tiles at least 50% covered by the screen-aligned box, even when the drag
  starts outside the grid. Releasing stores the new selection, replacing the
  previous one. Left-clicking outside the grid clears all selected tiles.
  The Main Hub and minimap block tile hover and new map selections; a drag
  started outside them is clipped at their boundaries, including on release.
  Mouse camera controls are disabled over the content panel and minimap; keyboard
  controls remain available. Minimap clicks and drags recenter in all camera states,
  subject to map snapping.
  Leaving the window or losing focus cancels the gesture and keeps the
  previous selection.
- Select a building in the Main Hub to preview it on the grid. Press `R` to
  rotate, left-click to place it, or right-click (or the panel's Close button)
  to cancel. The selected building remains active for repeated placement;
  choosing another resets its rotation.
  Buildings must fit inside the map and cannot overlap existing buildings;
  touching edges is allowed. Invalid footprints are shown in red and cannot
  be placed. Buildings are retained until the map is reloaded.
- `Draw.assetImageTexture` currently derives a full-image source rectangle;
  its `src_rec` option is not used.
- The developer overlay's map screen is currently an empty placeholder.
- `Timer.reset` assigns `elapsed_time`, but the declared field is
  `elapsed_time_sec`. The reset/restart path should be corrected before use.

## Review: memory and performance

This review covers the current application source, not third-party dependencies.
No application code was changed as part of the review.

### Findings

1. **Fixed — developer overlay allocations are frame-scoped.** `Dev` owns an
   arena allocator for developer draw temporaries. It is reset after each
   active overlay draw and retains capacity for subsequent frames, preventing
   repeated formatting and sentinel allocations from accumulating.
2. **Low, conditional — repeated dice rolls retain old result buffers with
   the current allocator.** `Dice.roll` frees the previous results before
   allocating new ones, but `Dice` receives the process arena allocator, whose
   individual frees do not reclaim memory. The app currently rolls only once
   during load, so this is not presently an unbounded runtime loop; repeated
   rolls would retain each previous buffer until shutdown. Use a reclaiming
   allocator for replaceable buffers if rolls become a repeated operation.
3. **Medium — map drawing submits every grid line every frame.** The default
   map issues 402 line draw calls per frame, including lines outside the
   visible region. This is modest at the current fixed dimensions, but scales
   with map width and height. Consider view culling or batching if the map grows
   or profiling shows this path is costly.
4. **Low, conditional — the default font fallback is later unloaded.**
   `getCustomFont` returns raylib's default font if loading the embedded font
   fails, but `App.deinit` unloads whichever font is stored. That can release a
   raylib-owned fallback as though it were an app-owned custom font. Track
   whether the custom font loaded successfully and only unload owned fonts.

### Validation

`zig build` completed successfully during this review. This confirms the
current build, but does not exercise the developer-overlay memory behavior or
the `Timer.reset` path.
