`timescale 1ns/1ps
module video_mux(input wire clk_pix,rst_n,show_bars,input wire [23:0] bars_rgb,text_rgb,
 input wire text_de,text_hs,text_vs,output wire [23:0] rgb,output wire de,hs,vs);
 reg [23:0] bars1,bars2;
 reg [1:0] mode_pipe;
 always @(posedge clk_pix or negedge rst_n) begin
  if(!rst_n) begin bars1<=0; bars2<=0; mode_pipe<=3; end
  else begin bars1<=bars_rgb; bars2<=bars1; mode_pipe<={mode_pipe[0],show_bars}; end
 end
 assign de=text_de; assign hs=text_hs; assign vs=text_vs;
 assign rgb=!de ? 24'b0 : mode_pipe[1] ? bars2 : text_rgb;
endmodule
