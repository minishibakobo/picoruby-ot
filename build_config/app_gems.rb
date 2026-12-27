# appが使うmrbgem。Rakefileが、R2P2-ESP32のbuild_config/xtensa-esp-femtoruby.rbの後ろに足す
MRuby.targets["esp32-femtoruby"].instance_eval do
  gem github: "minishibakobo/picoruby-mpu6886", checksum_hash: "ddc08834043ebbd48fb724c4ffdbe99367860718"
  gem github: "minishibakobo/picoruby-vl53l0x", checksum_hash: "588dcbad4c726e7da744696634c90465e48fd2e7"
  gem gemdir: File.expand_path("../../../mrbgems/picoruby-ws2812", __dir__)
end
