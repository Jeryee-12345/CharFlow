`timescale 1ns/1ps
module tb_tmds;
 reg clk=0,rst=1,de=0; reg [7:0] data=0; reg [1:0] ctrl=0; wire [9:0] sym;
 reg [9:0] expected [0:3]; integer i,j,accum=0,ones; reg [7:0] decoded; reg [8:0] q;
 always #5 clk=~clk;
 tmds_encoder dut(clk,rst,data,ctrl,de,sym);
 initial begin
  expected[0]=10'b1101010100; expected[1]=10'b0010101011; expected[2]=10'b0101010100; expected[3]=10'b1010101011;
  #1 rst=0; #1 rst=1;
  for(i=0;i<4;i=i+1) begin @(negedge clk); ctrl=i; @(posedge clk); #1; if(sym!==expected[i]) $fatal(1,"control %0d",i); end
  de=1;
  for(i=0;i<1024;i=i+1) begin
   @(negedge clk); data=(i*73+17)&255;
   @(posedge clk); #1;
   ones=0;
   for(j=0;j<10;j=j+1) ones=ones+sym[j];
   accum=accum+2*ones-10;
   if(accum>8 || accum< -8 || $signed(dut.disparity)!=accum) $fatal(1,"running disparity %0d",accum);
   q[8]=sym[8]; q[7:0]=sym[9] ? ~sym[7:0] : sym[7:0];
   decoded[0]=q[0];
   for(j=1;j<8;j=j+1) decoded[j]=q[8] ? (q[j]^q[j-1]) : ~(q[j]^q[j-1]);
   if(decoded!==data) $fatal(1,"roundtrip %0d",i);
  end
  $display("PASS: TMDS control symbols and data roundtrip"); $finish;
 end
endmodule
