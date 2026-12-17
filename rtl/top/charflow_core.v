`timescale 1ns/1ps
module charflow_core #(parameter integer SYS_HZ=27000000,BAUD=115200,PIXEL_HZ=25200000,
 BAR_CYCLES=PIXEL_HZ*5,GOWIN_STORAGE=0,parameter INIT_FILE="firmware/build/firmware.hex")(
 input wire clk_sys,clk_pix,rst_sys_n,rst_pix_n,uart_rx_pin,
 output wire [23:0] rgb,output wire de,hs,vs,uart_overflow);
 wire we; wire [11:0] addr; wire [7:0] data;
 wire [13:0] cursor_sys,cursor_pix;
 soc_top #(.CLK_HZ(SYS_HZ),.BAUD(BAUD),.INIT_FILE(INIT_FILE),.GOWIN_STORAGE(GOWIN_STORAGE)) soc(
 clk_sys,rst_sys_n,uart_rx_pin,we,addr,data,uart_overflow,cursor_sys);
 cursor_cdc cursor_bridge(clk_sys,rst_sys_n,clk_pix,rst_pix_n,cursor_sys,cursor_pix);
 video_core #(.PIXEL_HZ(PIXEL_HZ),.BAR_CYCLES(BAR_CYCLES)) video(
 clk_sys,clk_pix,rst_pix_n,we,addr,data,rgb,de,hs,vs,cursor_pix);
endmodule
