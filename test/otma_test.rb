require "board"

class OtmaTest < Picotest::Test
  # otma.rb の DRUM_INTERVAL
  STEP = 12
  FLASH = [0xFF] * 180
  BASIC = [[41], [42], [], [42, 47], [39], [42], [46], [42, 41], [41], [42], [39], [42, 47], [], [42], [46], [42, 41]]
  FILL_IN = [[36], [38, 50], [36, 39], [47, 41], [36], [38, 49], [36, 50, 39], [49]]

  def notes(step)
    Board.values_at(:uart, step * STEP).map { |bytes| bytes[1] }
  end

  def test_start
    Board.run("otma", frames: 0)
    assert_equal [{ unit: :ESP32_UART1, baudrate: 31_250, txd_pin: 22, rxd_pin: 19 }], Board.values(:uart_open)
    assert_equal [[0xB9, 32, 16], [0xC9, 0]], Board.values(:uart)
    assert_equal [33], Board.values(:rmt_open)
    assert_equal [GPIO::IN | GPIO::PULL_UP, GPIO::EDGE_FALL, 100], [Board.gpio[39].flags, Board.gpio[39].irq_event, Board.gpio[39].debounce]
    assert_equal 1, Board.unregistered
  end

  def test_plays_the_16_steps_and_repeats
    Board.run("otma", frames: STEP * 17)
    assert_equal BASIC + [BASIC[0]], (1..17).map { |step| notes(step) }
    assert_equal [0x99, 41, 0x46], Board.values_at(:uart, STEP)[0]
  end

  def test_button_flashes_and_plays_the_fill_in_once
    Board.run("otma", frames: STEP * 25, at: { STEP * 16 + 1 => -> { Board.press(39) } })
    assert_equal FLASH, Board.values_at(:led, STEP * 16 + 1)[0]
    assert_equal FILL_IN, (17..24).map { |step| notes(step) }
    assert_equal BASIC[8], notes(25)
  end

  def test_crash_flashes_the_leds
    Board.run("otma", frames: STEP * 22 + 1, at: { STEP * 16 + 1 => -> { Board.press(39) } })
    assert_equal false, Board.values_at(:led, STEP * 21).include?(FLASH)
    assert_equal true, Board.values_at(:led, STEP * 22).include?(FLASH)
  end

  def test_external_midi_is_sent_back
    Board.run("otma", frames: 3, at: { 1 => -> { Board.rx.push(0x99, 38, 100, 0x89, 38, 0) }, 2 => -> { Board.rx.push(5, 0x99, 49, 90) } })
    assert_equal [[0x99, 38, 100], [0x89, 38, 0]], Board.values_at(:uart, 1)
    assert_equal [[0x99, 49, 90]], Board.values_at(:uart, 2)
    assert_equal FLASH, Board.values_at(:led, 2)[0]
  end

  def test_led_colors
    Board.run("otma", frames: 5)
    bytes = Board.values_at(:led, 5)[0]
    assert_equal 180, bytes.size
    # 履歴 [1, 1, 1, 4, 4, 4]、step 0。LED 0 は色相 0、LED 30 は色相 300 (WS2812 が下位 8 bit の 44 と読む)
    assert_equal [7, 50, 7], bytes[0, 3]
    assert_equal [80, 78, 11], bytes[90, 3]
  end

  def test_led_colors_turn_with_the_steps
    Board.run("otma", frames: 15)
    # 履歴 [1, 1, 4, 4, 4, 4]、step 1。LED 0 は色相 3
    assert_equal [10, 50, 7], Board.values_at(:led, 15)[0][0, 3]
  end

  def test_external_midi_changes_the_led_colors
    Board.run("otma", frames: 5, at: { 1 => -> { Board.rx.push(0x99, 38, 100) } })
    changed = Board.values_at(:led, 5)[0]
    Board.run("otma", frames: 5)
    assert_equal false, changed == Board.values_at(:led, 5)[0]
  end
end
