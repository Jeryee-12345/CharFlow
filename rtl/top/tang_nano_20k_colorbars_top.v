`timescale 1ns/1ps
// Standalone HDMI diagnostic: continuous bars, without CPU or firmware.
module tang_nano_20k_colorbars_top(input wire I_clk,I_rst,
 output wire O_tmds_clk_p,O_tmds_clk_n,
 output wire [2:0] O_tmds_data_p,O_tmds_data_n);
 wire cs,cp,cf,rs,rp,rf,de,hs,vs;
 wire [9:0] x,y;
 wire [23:0] rgb;
 clock_reset clocks(I_clk,I_rst,cs,cp,cf,rs,rp,rf);
 video_timing timing(cp,rp,x,y,de,hs,vs);
 color_bars bars(x,de,rgb);
 hdmi_tx hdmi(cp,cf,rp,rf,rgb,de,hs,vs,
 O_tmds_clk_p,O_tmds_clk_n,O_tmds_data_p,O_tmds_data_n);
endmodule
