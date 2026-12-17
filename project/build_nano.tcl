# Candidate Nano 20K build. Run from repository root after building firmware.
set root [file normalize [file join [file dirname [info script]] ..]]
cd $root
if {![file exists firmware/build/firmware.hex]} { error "Build firmware first (make -C firmware)" }
set_device -name GW2AR-18C GW2AR-LV18QN88C8/I7
foreach directory {rtl/vendor/vexriscv rtl/vendor rtl/soc rtl/uart rtl/video rtl/clock rtl/hdmi rtl/top} {
 foreach source [glob -nocomplain $directory/*.v] { add_file $source }
}
add_file firmware/build/gowin_boot_storage.v
set_option -verilog_std sysv2017
add_file constraints/tang_nano_20k.cst
# This Gowin version activates only the last SDC file. Merge the reviewed
# base-clock and cursor-handshake constraints into one temporary build file.
set timing [open firmware/build/terminal_combined.sdc w]
foreach path {constraints/tang_nano_20k.sdc constraints/cursor_cdc.sdc} {
 set input [open $path r]
 puts $timing [read $input]
 close $input
}
close $timing
add_file firmware/build/terminal_combined.sdc
set_option -top_module tang_nano_20k_top
set_option -output_base_name charflow_nano
run all
