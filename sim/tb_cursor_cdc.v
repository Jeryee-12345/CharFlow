`timescale 1ns/1ps
module tb_cursor_cdc;
 reg cs=0,cp=0,rs=1,rp=1; reg [13:0] input_state=0;
 wire [13:0] output_state;
 reg [13:0] history[0:1023],last_held=0,last_out=0;
 reg last_req=0,was_busy=0;
 integer produced=0,consumed=0,i;
 always #7 cs=~cs;
 always #11 cp=~cp;
 cursor_cdc dut(cs,rs,cp,rp,input_state,output_state);
 always @(posedge cs) begin
  #1;
  if(rs) begin
   if(was_busy && dut.request==last_req && dut.held_state!==last_held) $fatal(1,"bundled data changed while busy");
   if(dut.request!=last_req) begin history[produced]=dut.held_state; produced=produced+1; end
   last_req=dut.request; last_held=dut.held_state; was_busy=(dut.request!=dut.ack_sync);
  end else begin produced=0; last_req=0; last_held=0; was_busy=0; end
 end
 always @(posedge cp) begin
  #1;
  if(rp) begin
   if(output_state!==last_out) begin
    if(consumed>=produced || output_state!==history[consumed]) $fatal(1,"non-atomic or reordered cursor state");
    consumed=consumed+1; last_out=output_state;
   end
  end else begin consumed=0; last_out=0; end
 end
 initial begin
  #1 rs=0; rp=0; #40; rs=1; #9; rp=1;
  for(i=1;i<=100;i=i+1) begin @(negedge cs); input_state=14'h3000+((i*73)%2400); end
  repeat(30) @(negedge cp);
  if(output_state!==input_state || consumed!=produced) $fatal(1,"latest cursor state did not converge");
  #1 rs=0; rp=0; input_state=0; #40;
  if(output_state!==0) $fatal(1,"CDC reset");
  rs=1; rp=1; @(negedge cs); input_state=14'h3000+2399;
  repeat(30) @(negedge cp);
  if(output_state!==input_state) $fatal(1,"CDC reset recovery");
  $display("PASS: atomic cursor CDC, busy stability, coalescing and reset recovery"); $finish;
 end
 initial begin #50000 $fatal(1,"CDC timeout"); end
endmodule
