#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
make -C firmware CROSS_COMPILE="${CROSS_COMPILE:-riscv-none-elf-}" all
build_dir=$(mktemp -d)
trap 'rm -rf "$build_dir"' EXIT
rtl=(rtl/vendor/vexriscv/*.v rtl/soc/*.v rtl/uart/*.v rtl/video/*.v rtl/clock/*.v rtl/hdmi/*.v rtl/top/*.v)
for bench in video apb_text uart uart_protocol apb_uart tmds text_renderer cursor_cdc cursor_overlay cursor_video bus decode boot_ram reset clock serializer hdmi colorbars_top system; do
  iverilog -g2012 -Wall -DCHARFLOW_SIM -s "tb_$bench" -o "$build_dir/tb_$bench" "${rtl[@]}" "sim/tb_$bench.v"
  vvp "$build_dir/tb_$bench"
done
# Confirm the board top elaborates in the portable functional simulation model.
iverilog -g2012 -Wall -DCHARFLOW_SIM -s tang_nano_20k_top -o "$build_dir/top" "${rtl[@]}"
cc -std=c99 -Wall -Wextra -Werror -Ifirmware/include firmware/src/terminal.c sim/tb_terminal.c -o "$build_dir/tb_terminal"
"$build_dir/tb_terminal"
cc -std=c99 -Wall -Wextra -Werror -Ifirmware/include firmware/src/terminal.c sim/tb_terminal_cursor.c -o "$build_dir/tb_terminal_cursor"
"$build_dir/tb_terminal_cursor"
cc -std=c99 -Wall -Wextra -Werror -Ifirmware/include firmware/src/terminal.c sim/tb_xy_backspace.c -o "$build_dir/tb_xy_backspace"
"$build_dir/tb_xy_backspace"
cc -std=c99 -Wall -Wextra -Werror -Ifirmware/include firmware/src/terminal.c sim/tb_extensions.c -o "$build_dir/tb_extensions"
"$build_dir/tb_extensions"
python3 sim/test_tools.py
python3 sim/test_extension_vectors.py
python3 scripts/serial_test.py unused --dry-run --row 3 --col 4 --text CharFlow > "$build_dir/serial_dry_run.json"
# Vendor library stays local; it is never copied into the repository.
if [[ -n "${GOWIN_SIMLIB:-}" ]]; then
  iverilog -g2012 -DGOWIN_PRIMITIVES -s tb_serializer -o "$build_dir/vendor_serializer" \
    rtl/hdmi/tmds_serializer.v sim/tb_serializer.v "$GOWIN_SIMLIB"
  vvp "$build_dir/vendor_serializer"
  iverilog -g2012 -s tb_gowin_ram -o "$build_dir/vendor_ram" \
    rtl/soc/boot_ram.v firmware/build/gowin_boot_storage.v sim/tb_gowin_ram.v "$GOWIN_SIMLIB"
  vvp "$build_dir/vendor_ram"
  iverilog -g2012 -DGOWIN_PRIMITIVES -s tb_clock -o "$build_dir/vendor_clock" \
    rtl/clock/clock_reset.v rtl/vendor/nano_video_pll.v sim/tb_clock.v "$GOWIN_SIMLIB"
  vvp "$build_dir/vendor_clock"
fi
