# The Town Where Shadows Run Late

This folder contains a self-contained, code-built 3D short project: the six-clip storyboard, a procedural SceneKit renderer, and local narration/foley assembly. It uses no downloaded models, images, music, or external video service. The finished render is written to `output/The-Town-Where-Shadows-Run-Late.mp4`.

The current session has no Roblox Studio MCP connection or Roblox Studio installation, so this project renders a Roblox-style block-character recreation locally with Apple's SceneKit. It is not captured from Roblox Studio; open the storyboard and renderer to adapt it to a connected Studio workflow if in-engine capture is required.

## Requirements

- macOS with Swift 5.8 or later and the Apple SceneKit, AVFoundation, and Metal frameworks
- The built-in `say` command (the default narrator is Samantha)

No Python packages, ffmpeg, network access, account sign-in, or Roblox asset uploads are needed.

## Render

Run these commands from the repository root:

```sh
swiftc -O -framework AppKit -framework AVFoundation -framework SceneKit -framework Metal -framework CoreVideo VideoProject/RenderShort.swift -o /tmp/render-in-this-town
/tmp/render-in-this-town --storyboard VideoProject/storyboard.json --output VideoProject/output/The-Town-Where-Shadows-Run-Late.mp4
```

The default render is 1080x1920, 60 fps, and 60 seconds. It synthesizes the six narration lines locally at the start of their respective clips, creates a light foley track, and muxes both into an MP4. There are no captions, dialogue, or music.

To inspect an individual shot first:

```sh
/tmp/render-in-this-town --storyboard VideoProject/storyboard.json --still 32.5 --width 540 --height 960 --output VideoProject/output/clip-4-preview.png
```

Optional `--seconds`, `--fps`, `--width`, `--height`, and `--voice` arguments support short/low-resolution previews and local narrator choices. The renderer refuses narration that will not fit its ten-second clip slot rather than silently truncating it.
