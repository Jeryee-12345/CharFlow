`timescale 1ns/1ps
module reset_sync(input wire clk,async_rst_n,output wire rst_n);
 (* ASYNC_REG="TRUE" *) reg [1:0] sync;
 always @(posedge clk or negedge async_rst_n)
  if(!async_rst_n) sync<=0; else sync<={sync[0],1'b1};
 assign rst_n=sync[1];
endmodule

// Nano 20K candidate: 27 MHz reference, 126 MHz serializer, 25.2 MHz pixel.
module clock_reset(input wire clk_in,reset_button,
 output wire clk_sys,clk_pix,clk_ser,output wire rst_sys_n,rst_pix_n,rst_ser_n);
 wire locked;
 assign clk_sys=clk_in;
`ifdef CHARFLOW_SIM
 reg ser=0,pix=0; reg [4:0] lock_count=0;
 always #3.968254 ser=~ser;
 always #19.841270 pix=~pix;
 always @(posedge clk_in or posedge reset_button)
  if(reset_button) lock_count<=0; else if(!lock_count[4]) lock_count<=lock_count+1'b1;
 assign clk_ser=ser; assign clk_pix=pix; assign locked=lock_count[4];
`else
 nano_video_pll pll(clk_in,reset_button,clk_ser,locked);
 CLKDIV #(.DIV_MODE("5"),.GSREN("false")) pix_div(
 .HCLKIN(clk_ser),.RESETN(locked && !reset_button),.CALIB(1'b1),.CLKOUT(clk_pix));
`endif
 wire reset_ok=locked && !reset_button;
 reset_sync sys_reset(clk_sys,reset_ok,rst_sys_n);
 reset_sync pix_reset(clk_pix,reset_ok,rst_pix_n);
 reset_sync ser_reset(clk_ser,reset_ok,rst_ser_n);
endmodule
