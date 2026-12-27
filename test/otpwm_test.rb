require "board"

class OtpwmTest < Picotest::Test
  def run_app(frames, at: {}, distance: 160)
    Board.run("otpwm", frames: frames, at: at, distance: distance)
  end

  def far(distance)
    -> { Board.distance = distance }
  end

  def press
    -> { Board.press(39) }
  end

  def test_start
    run_app(0)
    assert_equal [[33, 100, 0]], Board.values(:pwm_open)
    assert_equal [26], Board.values(:rmt_open)
    assert_equal [{ unit: :ESP32_I2C0, frequency: 100_000, sda_pin: 25, scl_pin: 21 }], Board.values(:i2c_open)
    assert_equal [GPIO::IN | GPIO::PULL_UP, GPIO::EDGE_FALL, 100], [Board.gpio[39].flags, Board.gpio[39].irq_event, Board.gpio[39].debounce]
    assert_equal 1, Board.unregistered
  end

  # 距離は 20 から始まり、毎周、差の半分だけ近づく。周波数は 200 * 5 ** ((距離 - 20) / 280)
  def test_distance_sets_the_frequency
    run_app(3)
    assert_equal [299, 365, 403], Board.values(:frequency)
  end

  def test_the_ends_of_the_range
    run_app(20, distance: 300)
    assert_equal true, Board.values(:frequency).last.between?(985, 1000)
    run_app(20, distance: 20)
    assert_equal [200], Board.values(:frequency)
  end

  def test_button_toggles_the_sound
    run_app(6, at: { 3 => press, 5 => press })
    assert_equal [0], Board.values_at(:duty, 1)
    assert_equal [40], Board.values_at(:duty, 3)
    assert_equal [0], Board.values_at(:duty, 5)
    assert_equal [0xFF] * 87, Board.values_at(:led, 3)[0]
  end

  def test_a_distance_out_of_range_changes_nothing
    run_app(6, at: { 2 => far(-1), 3 => far(19), 4 => far(301), 6 => far(160) })
    assert_equal [299, 365], Board.values(:frequency)
    assert_equal [0], Board.values(:duty)
  end

  def test_led_colors
    run_app(8)
    bytes = Board.values(:led)[0]
    assert_equal 87, bytes.size
    # 距離 90、duty 40 で、LED 0 は色相 276 (WS2812 が下位 8 bit の 20 と読む)、彩度 200、輝度 69
    assert_equal [40, 69, 14], bytes[0, 3]
    assert_equal [1, 5], Board.out.select { |kind, _, _| kind == :led }.map { |_, _, frame| frame }
  end
end
