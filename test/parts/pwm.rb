class PWM
  def initialize(pin, frequency:, duty:)
    Board.record(:pwm_open, [pin, frequency, duty])
  end

  def frequency(value)
    Board.record(:frequency, value)
  end

  def duty(value)
    Board.record(:duty, value)
  end
end
