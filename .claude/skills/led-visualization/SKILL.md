---
name: led-visualization
description: Explains how the WS2812 LED code of otma.rb, otpwm.rb and otv.rb turns drum hits and distance into colors, and what breaks when it changes. Use when changing LED colors, patterns, brightness, LED count or the LED driver, or when the drum tempo changes after an LED change.
---

# LED visualization

The driver is `src_components/R2P2-ESP32/mrbgems/picoruby-ws2812`. It is a copy with an API of its own (`WS2812.new(RMTDriver.new(pin))`, `show_hsb_hex`, `flash!`). The current ksbmyk/picoruby-ws2812 has a different constructor, different value ranges and a default brightness of 5 %, so it cannot replace the copy without rewriting the apps.

## Hue is 0-255, not 0-383

- `show_hsb_hex` takes `hue << 16 | saturation << 8 | brightness`, each 0-255, and keeps only the low 8 bits of the hue. A full color circle is 256.
- The apps calculate hue modulo 384. A hue from 256 to 383 is therefore shown as 0 to 127, and that half of the circle appears twice. The current look depends on this, so changing 384 to 256 changes the colors.

## The LED code sets the tempo of otma.rb

- The main loop of `otma.rb` has no sleep. A drum step is every `DRUM_INTERVAL` turns of the loop, not a time.
- Anything that makes a turn slower, such as more LEDs or more frequent `show` calls, slows the drums. After such a change, the user has to check the tempo on the board.

## Where the colors come from

| App | Hue | Brightness |
|---|---|---|
| `otma.rb` | the last 3 drum groups played and the last 3 received by MIDI, repeated along the strip and turned by the step | brightest in the middle of the strip, higher in a fill-in |
| `otpwm.rb`, `otv.rb` | one of 4 distance bands, plus an offset from the distance and the LED position | from the duty |

A crash cymbal and the button turn all LEDs white with `flash!`.

`otpwm.rb` and `otv.rb` each hold their own copy of `AmbientLEDVisualizer` and `NoiseInstrument`, because one app is one file on the board. Change both.

`rake test` checks the bytes sent to the LEDs without a board.
