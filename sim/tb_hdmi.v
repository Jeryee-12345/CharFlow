`timescale 1ns/1ps
module tb_hdmi;
 reg cp=0,cf=0,rst=1,de=0,hs=0,vs=0; reg [23:0] rgb=0;
 wire kp,kn; wire [2:0] dp,dn;
 reg [9:0] control[0:3]; integer i;
 always #25 cp=~cp;
 always #5 cf=~cf;
 hdmi_tx dut(cp,cf,rst,rst,rgb,de,hs,vs,kp,kn,dp,dn);
 function [7:0] decode;
 input [9:0] symbol;
 reg [7:0] q; integer bit_no;
 begin
  q=symbol[9] ? ~symbol[7:0] : symbol[7:0];
  decode[0]=q[0];
  for(bit_no=1;bit_no<8;bit_no=bit_no+1)
   decode[bit_no]=symbol[8] ? (q[bit_no]^q[bit_no-1]) : ~(q[bit_no]^q[bit_no-1]);
 end endfunction
 initial begin
  control[0]=10'b1101010100; control[1]=10'b0010101011; control[2]=10'b0101010100; control[3]=10'b1010101011;
  #1 rst=0; #1 rst=1;
  for(i=0;i<4;i=i+1) begin
   @(negedge cp); {vs,hs}=i; @(posedge cp); #1;
   if(dut.blue!==control[i] || dut.red!==control[0] || dut.green!==control[0]) $fatal(1,"DVI control channel");
  end
  for(i=0;i<256;i=i+1) begin
   @(negedge cp); de=1; rgb={8'(i),8'(255-i),8'(i^85)};
   @(posedge cp); #1;
   if(decode(dut.red)!==rgb[23:16] || decode(dut.green)!==rgb[15:8] || decode(dut.blue)!==rgb[7:0]) $fatal(1,"RGB channel order i=%0d rgb=%h decoded=%h %h %h symbols=%h %h %h",i,rgb,decode(dut.red),decode(dut.green),decode(dut.blue),dut.red,dut.green,dut.blue);
  end
  $display("PASS: DVI control mapping and RGB channel order"); $finish;
 end
endmodule
