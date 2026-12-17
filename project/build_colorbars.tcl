# Standalone continuous color bars. Uses the same verified board clock/HDMI pins.
set root [file normalize [file join [file dirname [info script]] ..]]
cd $root
set_device -name GW2AR-18C GW2AR-LV18QN88C8/I7
foreach source {
 rtl/vendor/nano_video_pll.v rtl/clock/clock_reset.v
 rtl/video/video_timing.v rtl/video/color_bars.v
 rtl/hdmi/tmds_encoder.v rtl/hdmi/tmds_serializer.v rtl/hdmi/hdmi_tx.v
 rtl/top/tang_nano_20k_colorbars_top.v
} { add_file $source }
add_file constraints/tang_nano_20k_colorbars.cst
add_file constraints/tang_nano_20k.sdc
set_option -verilog_std sysv2017
set_option -top_module tang_nano_20k_colorbars_top
set_option -output_base_name charflow_nano
run all
