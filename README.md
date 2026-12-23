# helloredio

A native EdgeTX theme for the **HelloRadio V12 / V12 MAX**, targeting
**EdgeTX 3.0.0-rc1** and its **320×240** screen. Cobalt blue and CNC red,
dark navy surfaces, pale text, red selection accents and amber warnings.
The UI uses lighter blue/red tints where dark foreground text needs contrast.

[Download the theme ZIP](https://github.com/szkocot/helloredio/raw/refs/heads/main/helloredio.zip)
and copy its `THEMES/helloredio` folder to your SD card.

![Concept preview; illustrative controls and values](preview.png)

## Install

1. Extract `helloredio.zip` on your computer.
2. Copy the extracted `THEMES/helloredio` folder to the SD card's `THEMES`
   directory. The resulting path must be `/THEMES/helloredio/theme.yml`.
3. Safely eject, then open **Themes** in the radio settings. Select
   **helloredio**, open its context menu and choose **Set Active**.
   Restart the radio if the new folder is not listed.

To revert, select your previous theme. The archive contains only this theme's
folder; installing it does not require replacing radio/model settings.

## What is included

- `theme.yml`: all 13 RC1 color roles, including quick menu colors.
- `background_320x240.png`: quiet, geometric blue/red home background.
- `logo.png`: theme selector artwork at the radio's native resolution.
- `readme.txt`: installation and validation notes.

The preview above is an illustration, **not a simulator screenshot**. A native
theme changes colors and the background; widget layout, model pictures and
startup screens are configured separately. No Lua script is required.
Gallery submission screenshots are omitted: RC1 loads the theme and selector
logo without them.

## Matching GPSQR widget

The [GPSQR fork](https://github.com/szkocot/GPSQR) includes the matching
helloredio palette and the V12's compact layout. Green status indicators,
amber warnings and the black/white QR code retain their original meanings.
GPSQR is distributed separately under its upstream MIT license.

## Validation and sources

Checked against the tagged RC1 [theme loader](https://github.com/EdgeTX/edgetx/blob/v3.0.0-rc1/radio/src/gui/colorlcd/themes/theme_manager.cpp),
[control styles](https://github.com/EdgeTX/edgetx/blob/v3.0.0-rc1/radio/src/gui/colorlcd/libui/etx_lv_theme.cpp),
and [V12 display definition](https://github.com/EdgeTX/edgetx/blob/v3.0.0-rc1/radio/src/boards/hw_defs/v12.json).
Palette inspired by the [blue/red V12 MAX product photograph](https://www.lindinger.at/en/RC-ELECTRONICS/TRANSMITTERS/Transmitters/for-Aircraft/HelloRadio-V12-MAX-2.4GHz-ELRS-LBT-remote-control-Mode-2-blue-red/9818726).
Artwork is original; the retailer photo is not included in the theme.

`python3 tools/check.py` checks the YAML shape, all color roles, PNG chunks and
dimensions, principal text contrast pairs, and the archive contents. These are
static checks; **simulator and physical radio appearance remain untested**.
Third-party widgets may use their own colors.

To regenerate the artwork on macOS, run from this directory:

```sh
swift -module-cache-path /private/tmp/helloredio-swift-cache tools/render.swift
```

## License

The original theme, artwork and accompanying tools are licensed under the [MIT License](LICENSE). EdgeTX, GPSQR and any other third-party materials retain their own licenses.
