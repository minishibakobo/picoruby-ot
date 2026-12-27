require "board"

class OtvTest < Picotest::Test
  def lines
    Board.values(:uart).map { |bytes| bytes.map { |byte| byte.chr }.join }
  end

  def test_start
    Board.run("otv", frames: 0)
    assert_equal [{ unit: :ESP32_UART0, baudrate: 115_200 }], Board.values(:uart_open)
    assert_equal [26], Board.values(:rmt_open)
    assert_equal [{ unit: :ESP32_I2C0, frequency: 100_000, sda_pin: 25, scl_pin: 21 }], Board.values(:i2c_open)
    assert_equal [GPIO::IN | GPIO::PULL_UP, GPIO::EDGE_FALL, 100], [Board.gpio[39].flags, Board.gpio[39].irq_event, Board.gpio[39].debounce]
    assert_equal 1, Board.unregistered
  end

  def test_sends_the_frequency_and_the_duty
    Board.run("otv", frames: 4, distance: 160, at: { 3 => -> { Board.press(39) } })
    assert_equal ["<F:299,D:50>\n", "<F:299,D:0>\n", "<F:365,D:0>\n", "<F:365,D:40>\n", "<F:403,D:40>\n", "<F:424,D:40>\n"], lines
    assert_equal [0xFF] * 87, Board.values_at(:led, 3)[0]
  end

  def test_a_distance_out_of_range_sends_nothing
    Board.run("otv", frames: 3, distance: 301)
    assert_equal [], lines
  end

  def test_led_colors
    Board.run("otv", frames: 1, distance: 160)
    bytes = Board.values(:led)[0]
    assert_equal 87, bytes.size
    # 距離 90、duty 40 で、LED 0 は色相 276 (WS2812 が下位 8 bit の 20 と読む)、彩度 200、輝度 69
    assert_equal [40, 69, 14], bytes[0, 3]
  end
end
