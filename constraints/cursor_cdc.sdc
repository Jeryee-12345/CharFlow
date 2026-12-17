# Cursor bundled-data handshake only; do not group/cut the video clocks globally.
# First synchronizer stages may sample an asynchronous toggle; stage-to-stage
# resolution paths remain timed at the destination clock period.
set_false_path -to [get_pins {core/cursor_bridge/req_meta_s0/D}]
set_false_path -to [get_pins {core/cursor_bridge/ack_meta_s0/D}]
# held_state is stable before request propagation through two pixel stages and
# remains stable until the returned acknowledge crosses two system stages.
# 30 ns is below one 39.682 ns pixel period (capture is >= two periods later).
set_max_delay -from [get_pins {core/cursor_bridge/held_state*_s0/Q}] -to [get_pins {core/cursor_bridge/cursor_state_pix*_s0/D}] 30
set_min_delay -from [get_pins {core/cursor_bridge/held_state*_s0/Q}] -to [get_pins {core/cursor_bridge/cursor_state_pix*_s0/D}] 0
