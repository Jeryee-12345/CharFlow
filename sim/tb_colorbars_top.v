`timescale 1ns/1ps
module tb_colorbars_top;
 reg clk=0,reset=0;
 wire kp,kn; wire [2:0] dp,dn;
 integer i,ex,ey;
 reg [23:0] expected;
 reg [9:0] control[0:3];
 reg [1:0] cv;
 always #18.518519 clk=~clk;
 tang_nano_20k_colorbars_top dut(clk,reset,kp,kn,dp,dn);
 function [7:0] decode;
 input [9:0] symbol;
 reg [7:0] q; integer b;
 begin
  q=symbol[9] ? ~symbol[7:0] : symbol[7:0];
  decode[0]=q[0];
  for(b=1;b<8;b=b+1) decode[b]=symbol[8] ? (q[b]^q[b-1]) : ~(q[b]^q[b-1]);
 end endfunction
 initial begin
  control[0]=10'b1101010100; control[1]=10'b0010101011;
  control[2]=10'b0101010100; control[3]=10'b1010101011;
  #1 reset=1; #100 reset=0;
  wait(dut.rp);
  for(i=0;i<800*525;i=i+1) begin
   @(posedge dut.cp);
   ex=i%800; ey=i/800;
   if(dut.x!==ex || dut.y!==ey) $fatal(1,"diagnostic timing");
   cv={!(ey>=490 && ey<492),!(ex>=656 && ex<752)};
   expected=0;
   if(ex<640 && ey<480) case(ex/80)
    0:expected=24'hffffff; 1:expected=24'hffff00;
    2:expected=24'h00ffff; 3:expected=24'h00ff00;
    4:expected=24'hff00ff; 5:expected=24'hff0000;
    6:expected=24'h0000ff; default:expected=0;
   endcase
   #1;
   if(ex<640 && ey<480) begin
    if({decode(dut.hdmi.red),decode(dut.hdmi.green),decode(dut.hdmi.blue)}!==expected)
     $fatal(1,"diagnostic RGB at %0d,%0d",ex,ey);
   end else if(dut.hdmi.blue!==control[cv] || dut.hdmi.red!==control[0] || dut.hdmi.green!==control[0])
    $fatal(1,"diagnostic blanking control");
  end
  if(dut.x!==0 || dut.y!==0) $fatal(1,"diagnostic frame wrap");
  $display("PASS: standalone color-bar top, complete frame and encoded HDMI channels");
  $finish;
 end
 initial begin #40000000 $fatal(1,"diagnostic timeout"); end
endmodule
