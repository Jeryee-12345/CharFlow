`timescale 1ns/1ps
module tb_cursor_video;
 reg cp=0,cs=0,rst=1,we=0;
 reg [11:0] wa=0;
 wire [23:0] rgb; wire de,hs,vs;
 integer i,j,ex,ey;
 reg [23:0] expected;
 always #5 cp=~cp;
 always #7 cs=~cs;
 video_core #(.BAR_CYCLES(1)) dut(cs,cp,rst,we,wa,8'h20,rgb,de,hs,vs,{2'b01,12'd81});
 initial begin
  #1 rst=0;
  for(i=0;i<2400;i=i+1) begin @(negedge cs); we=1; wa=i; end
  @(negedge cs); we=0;
  @(negedge cp); rst=1;
  for(i=0;i<800*525+2;i=i+1) begin
   @(posedge cp); #1;
   if(i>3) begin
    j=i-1; ex=j%800; ey=(j/800)%525;
    expected=(ex>=8 && ex<16 && ey>=30 && ey<32) ? 24'hffffff : 24'h0;
    if(rgb!==expected || de!==(ex<640 && ey<480)) $fatal(1,"cursor/text alignment %0d,%0d",ex,ey);
   end
  end
  $display("PASS: full-frame cursor overlay aligns with text RAM/ROM and blanking"); $finish;
 end
endmodule
