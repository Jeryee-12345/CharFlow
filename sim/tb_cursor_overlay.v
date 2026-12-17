`timescale 1ns/1ps
module tb_cursor_overlay;
 reg clk=0,rst=1,de=1; reg [13:0] state=0;
 reg [11:0] addr=123; reg [3:0] row=0;
 reg [23:0] text=24'h123456; wire [23:0] rgb;
 integer i,cycle_no; reg phase;
 always #5 clk=~clk;
 cursor_overlay #(.BLINK_CYCLES(4)) dut(clk,rst,state,addr,row,text,de,rgb);
 task settle; begin repeat(2) @(posedge clk); #1; end endtask
 initial begin
  #1 rst=0; #1 rst=1;
  @(negedge clk); state={2'b01,12'd123};
  for(i=0;i<16;i=i+1) begin
   @(negedge clk); row=i; settle();
   if(rgb!==(i>=14 ? 24'hffffff : text)) $fatal(1,"underline row %0d",i);
  end
  @(negedge clk); addr=124; settle(); if(rgb!==text) $fatal(1,"adjacent cell");
  @(negedge clk); addr=123; de=0; settle(); if(rgb!==text) $fatal(1,"blanking");
  @(negedge clk); de=1; state={2'b00,12'd123}; settle(); if(rgb!==text) $fatal(1,"disabled");
  @(negedge clk); state={2'b11,12'd123};
  for(cycle_no=0;cycle_no<13;cycle_no=cycle_no+1) begin
   @(posedge clk); #1; phase=((cycle_no/4)%2)==0;
   if(rgb!==(phase ? 24'hffffff : text)) $fatal(1,"blink cycle %0d",cycle_no);
  end
  // Change position while hidden: visible immediately at the new cell.
  @(negedge clk); state={2'b11,12'd124}; addr=124;
  settle(); if(rgb!==24'hffffff) $fatal(1,"movement restart");
  $display("PASS: underline geometry, cell boundaries, blanking, enable, blink and movement restart"); $finish;
 end
endmodule
