# picoruby-ot

Musical instruments for the **M5 ATOM Matrix (ESP32-PICO-D4)**, written in PicoRuby on [R2P2-ESP32](https://github.com/picoruby/R2P2-ESP32).

| App | What it does |
|---|---|
| `otma.rb` | Plays a drum pattern on a MIDI sound module and shows it on an LED strip |
| `otpwm.rb` | Turns the distance to your hand into the pitch of a PWM speaker |
| `otv.rb` | The same instrument, but sends the pitch to Chrome over USB serial instead of playing it |

The apps are in `src_components/R2P2-ESP32/storage/home/`.

## Wiring

| Part | `otma.rb` | `otpwm.rb` | `otv.rb` |
|---|---|---|---|
| Button (built in) | GPIO39 | GPIO39 | GPIO39 |
| WS2812 LED strip | GPIO33, 60 LEDs | GPIO26, 29 LEDs | GPIO26, 29 LEDs |
| MIDI unit (SAM2695 or compatible) | TX GPIO22, RX GPIO19 | | |
| VL53L0X (Unit ToF) and MPU6886 (built in) | | SDA GPIO25, SCL GPIO21 | SDA GPIO25, SCL GPIO21 |
| PWM speaker | | GPIO33 | |

## Playing

### otma.rb

- Repeats a pattern of 16 steps on MIDI channel 10 at 31250 bps
- The button flashes the LEDs and plays a fill-in of 8 steps
- Drum notes received by MIDI are sent on to the sound module and change the LED colors
- A crash cymbal (note 49) flashes the LEDs
- The tempo is `DRUM_INTERVAL`, counted in turns of the main loop. The loop does not sleep, so the tempo also depends on the speed of the VM

### otpwm.rb

- 20 mm to 300 mm becomes 200 Hz to 1000 Hz, on a logarithmic scale. A distance outside the range keeps the last sound
- The speaker starts muted. The button turns the sound on and off
- The LED colors follow the distance
- `NOISE_MODE = true` plays noise instead of a tone. `DEBUG = true` prints the distance and the frequency to the serial console
- The accelerometer is initialized, but its values are not used

### otv.rb

- Sends `<F:frequency,D:duty>` lines at 115200 bps on UART0, the USB serial port
- Open ruby_sound_visualizer in Chrome and connect it with Web Serial to hear the tone
- It starts muted. The button switches the duty between 0 and 40

## Build and flash

You need:

- [ESP-IDF](https://github.com/espressif/esp-idf/tree/v5.5.4) v5.5, in `~/esp/esp-idf` or where `IDF_PATH` points
- The CRuby in `.ruby-version`, with Bundler
- git and a C compiler

```bash
rake init APP=otma    # get R2P2-ESP32 and build. Once
rake flash
rake monitor          # Ctrl-] quits
```

`APP` names the app that starts when the board starts. Without it the board starts the R2P2 shell. After an edit, or to change the app:

```bash
rake build APP=otpwm && rake flash
```

`rake -T` lists the tasks. Every task also runs with [picorake](https://github.com/minishibakobo/picorake), which is rake on PicoRuby.

| Variable | Meaning |
|---|---|
| `PORT` | The serial port. Without it, the connected board is found |
| `FLASH_BAUD` | The speed of `rake flash`. 115200 when not set |

`rake init` puts R2P2-ESP32 in `components/`, which is not in git. It copies the gems of `src_components/R2P2-ESP32/mrbgems`, adds `build_config/app_gems.rb` to the build config of R2P2-ESP32, and compiles the apps to `.mrb`. The apps run on the mruby/c VM.

## Tests

`rake test` needs no board and no ESP-IDF. It needs [`pico`](https://github.com/minishibakobo/picoruby-selfhost) and the PicoRuby in `pico.yml`. It compiles every app with the `mrbc` of that PicoRuby, then runs each app with stand-ins for the parts (`test/parts`) and checks what goes to MIDI, the speaker, the serial port and the LEDs.

```bash
rake test
bundle install && rake lint    # RuboCop on the code that CRuby runs
```

The tests run on the mruby VM of the host. Timing, sound, light and the firmware build itself have to be checked with the board. The firmware build with the versions below and the apps on it are not yet verified on a board.

## Versions

| What | Where |
|---|---|
| R2P2-ESP32, and with it the PicoRuby of the firmware | `R2P2_COMMIT` in `Rakefile` |
| picoruby-mpu6886, picoruby-vl53l0x | `build_config/app_gems.rb` |
| The PicoRuby and the tools of the tests | `pico.yml`, `pico.lock` |
| esp_flash, RuboCop | `Gemfile.lock` |

The PicoRuby in `pico.lock` has to be the one R2P2-ESP32 uses; `rake init` stops when they differ. After changing `R2P2_COMMIT`, run `rake update`, which deletes `components/R2P2-ESP32` and builds again. After changing `build_config/app_gems.rb`, `rake cleanbuild` is enough.

## License

MIT (see `LICENSE`). `src_components/R2P2-ESP32/mrbgems/picoruby-ws2812` is by Miyuki Koshiba, also MIT.
