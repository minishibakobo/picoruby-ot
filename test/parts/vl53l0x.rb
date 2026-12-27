class VL53L0X
  def initialize(_i2c); end

  def read_distance
    Board.distance
  end
end
