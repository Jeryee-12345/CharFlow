`timescale 1ns/1ps
module tb_serializer;
`ifdef GOWIN_PRIMITIVES
 GSR GSR(1'b1);
`endif
 reg cp=0,cf=0,rst=1;
 reg [9:0] word=10'b1010011011;
 wire dp,dn,kp,kn;
 reg [9:0] history[0:511];
 reg [9:0] captured=0;
 reg prev_clock=0;
 integer produced=0,bit_index=-1,matched=-1,checked=0,k;
 always #5 cf=~cf;
 always #25 cp=~cp;
 tmds_serializer data(cp,cf,rst,word,dp,dn);
 tmds_serializer clock_lane(cp,cf,rst,10'b0000011111,kp,kn);
 always @(negedge cp) if(rst) word<=word+10'd73;
 always @(posedge cp) if(rst) begin history[produced]=word; produced=produced+1; end
 always @(cf) begin
  #1;
  if(rst) begin
   if(dp!==~dn || kp!==~kn) $fatal(1,"differential output");
   if(kp && !prev_clock) bit_index=0;
   if(bit_index>=0 && bit_index<10) begin
    captured[bit_index]=dp;
    if(bit_index==9) begin
     if(matched<0 && produced>10) begin
      for(k=0;k<produced;k=k+1) if(history[k]===captured) matched=k;
     end else if(matched>=0) begin
      matched=matched+1;
      if(captured!==history[matched]) $fatal(1,"serialization order at %0d: %h != %h",matched,captured,history[matched]);
      checked=checked+1;
      if(checked==50) begin $display("PASS: DDR serializer bit order, continuous words and differential outputs"); $finish; end
     end
    end
    bit_index=bit_index+1;
   end
   prev_clock=kp;
  end
 end
 initial begin #1 rst=0; #79 rst=1; #15000 $fatal(1,"serializer timeout"); end
endmodule
