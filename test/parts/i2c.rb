class I2C
  def initialize(**options)
    Board.record(:i2c_open, options)
  end
end
