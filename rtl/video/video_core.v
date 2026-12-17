`timescale 1ns/1ps
module video_core #(parameter integer PIXEL_HZ=25200000,BAR_CYCLES=PIXEL_HZ*5,
 CURSOR_BLINK_CYCLES=PIXEL_HZ/2)(
 input wire clk_sys,clk_pix,rst_pix_n,input wire text_we,
 input wire [11:0] text_addr,input wire [7:0] text_data,
 output wire [23:0] rgb,output wire de,hs,vs,input wire [13:0] cursor_state);
 wire [9:0] x,y; wire raw_de,raw_hs,raw_vs,show_bars;
 wire [23:0] bars_rgb,text_rgb,cursor_rgb; wire tde,ths,tvs;
 wire [11:0] ra; wire [7:0] ch,fc,gd; wire [3:0] fr;
 video_timing timing(clk_pix,rst_pix_n,x,y,raw_de,raw_hs,raw_vs);
 startup_mode #(.PIXEL_HZ(PIXEL_HZ),.BAR_CYCLES(BAR_CYCLES)) startup(clk_pix,rst_pix_n,show_bars);
 color_bars bars(x,raw_de,bars_rgb);
 text_ram ram(clk_sys,text_we,text_addr,text_data,clk_pix,ra,ch);
 font_rom font(clk_pix,fc,fr,gd);
 text_renderer renderer(clk_pix,rst_pix_n,x,y,raw_de,raw_hs,raw_vs,ch,gd,ra,fc,fr,text_rgb,tde,ths,tvs);
 cursor_overlay #(.BLINK_CYCLES(CURSOR_BLINK_CYCLES)) cursor(
 clk_pix,rst_pix_n,cursor_state,ra,y[3:0],text_rgb,tde,cursor_rgb);
 video_mux mux(clk_pix,rst_pix_n,show_bars,bars_rgb,cursor_rgb,tde,ths,tvs,rgb,de,hs,vs);
endmodule
