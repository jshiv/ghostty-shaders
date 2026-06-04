# ghostty-shaders

Custom GLSL shaders for [Ghostty](https://ghostty.org), plus a small helper
script for switching and **layering** them.

## Contents

| File | Description |
|------|-------------|
| `shaders/liquid_light.glsl` | Procedural caustics ("liquid light") via double domain-warped fBm. Blends into the terminal's dark background and fades out behind text, so your content stays readable. |
| `ghostty-shader` | CLI helper to set / stack / disable the active `custom-shader` line(s) in your Ghostty config. |

## Install

1. Copy the shaders into Ghostty's shader directory:

   ```sh
   mkdir -p ~/.config/ghostty/shaders
   cp shaders/*.glsl ~/.config/ghostty/shaders/
   ```

2. Put the helper script somewhere on your `PATH`:

   ```sh
   cp ghostty-shader ~/.local/bin/ghostty-shader
   chmod +x ~/.local/bin/ghostty-shader
   ```

   > The script edits the macOS config at
   > `~/Library/Application Support/com.mitchellh.ghostty/config`.
   > On Linux, change the `config` path near the top of the script to
   > `~/.config/ghostty/config`.

## Usage

```sh
ghostty-shader                       # show current + list available shaders
ghostty-shader liquid_light          # use a single shader
ghostty-shader cursor_blaze galaxy   # layer multiple (each takes the previous shader's output as input)
ghostty-shader off                   # remove all custom-shader lines
```

After changing shaders, **quit Ghostty (⌘Q) and relaunch** to apply.

## Notes on layering

Ghostty applies `custom-shader` lines in order: the first shader receives the
terminal screen as `iChannel0`, and each subsequent shader receives the previous
shader's output. A background effect should sample `iChannel0` and blend into the
dark areas (as `liquid_light.glsl` does) so the terminal text remains visible —
otherwise it will paint over everything.

Tuning knob in `liquid_light.glsl`: `blendStrength` (default `0.30`) controls how
strongly the effect shows through.
