# appが使うmrbgem。Rakefileが、R2P2-ESP32のbuild_config/xtensa-esp-femtoruby.rbの後ろに足す
MRuby.targets["esp32-femtoruby"].instance_eval do
  gem github: "minishibakobo/picoruby-mpu6886", checksum_hash: "b7d82a31dd4bcf81cc0ef8530a4294987607ad28"
  gem github: "minishibakobo/picoruby-vl53l0x", checksum_hash: "0e7c0ea556ea8374a44fd2ac5088ad2339e1a3e3"
  gem gemdir: File.expand_path("../../../mrbgems/picoruby-ws2812", __dir__)
end
