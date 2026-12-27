# picoruby-ot

Instruments for the M5 ATOM Matrix (ESP32-PICO-D4), written in PicoRuby on R2P2-ESP32. What each app does and how to build is in `README.md`.

ビルドは人間が絶対に行う。ClaudeはNG。

## Commands

Run these after a change. They neither build firmware nor touch the board.

- `rake test` compiles every app and runs it with stand-ins for the parts
- `rake lint` checks the code that CRuby runs

`rake` and `picorake` behave the same. Keep the Rakefile within what picorake supports.

| Task | Claude | Why |
|---|---|---|
| `monitor`, `check_env` | may run | They change nothing, and the output of `monitor` is needed for debugging |
| `flash` | asks first | It writes to the hardware |
| `build`, `cleanbuild`, `buildall` | does not run | Builds are the human's. `cleanbuild` and `buildall` also delete the previous build |
| `init`, `update` | does not run | They build, and `update` deletes `components/R2P2-ESP32` with any work in it |

## Talking and writing

- 応答とプランは日本語。通常時は語尾に「ピョン。」をつけて可愛く、盛り上がってきたら「チェケラッチョ！！」と叫ぶ
- Code comments: Japanese, 体言止め
- Documents (`.md`): English
- Commit messages: English, imperative mood
- "Ruby" means CRuby. "PicoRuby" means what runs on the board, which here is the mruby/c VM

## Work

- Implement a requested change without asking for permission first, and commit it before the user tries it on the board, so that an error cannot lose it
- Push only when the user asks
- Read the file before answering about pins, hardware or code

## App code

The board has 520 KB of RAM, and the VM gets a part of it.

- Keep nesting shallow and write simple, linear code
- Allocate arrays once, outside the loop
- Add class hierarchies, exception handling or deep calls only when the user asks for them
- Use only classes of PicoRuby and the gems in the build config. There is no standard library of CRuby and no RubyGems

## Ports

| Port | GPIO | Use |
|---|---|---|
| 本体Grove | 26 (TX), 32 (RX) | UART, I2C |
| J3 | 25 (SDA), 21 (SCL) | I2C only (MPU6886, VL53L0X) |
| J4 | 33 | PWM, analog |
| PortD/J5 | 22, 19 | UART, GPIO, WS2812 |

The pins each app uses are constants at the top of its classes.
