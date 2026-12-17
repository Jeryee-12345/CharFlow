`timescale 1ns/1ps
module tb_boot_ram;
 reg clk=0,rst=1,ir=0,dr=0,we=0; reg [29:0] ia=0,da=0;
 reg [31:0] wd=0; reg [3:0] sel=15;
 wire iack,ie,dack,de; wire [31:0] id,dd;
 always #5 clk=~clk;
 boot_ram #(.INIT_FILE("")) dut(clk,rst,ir,ia,iack,ie,id,dr,we,da,wd,sel,dack,de,dd);
 task write_word; input [31:0] d; input [3:0] mask;
 begin @(negedge clk); dr=1; we=1; wd=d; sel=mask; @(negedge clk); if(!dack || de) $fatal(1,"write ack"); dr=0; we=0; @(negedge clk); end endtask
 initial begin
  #1 rst=0; #1 rst=1;
  write_word(32'h12345678,15); write_word(32'hdeadbeef,5);
  @(negedge clk); ir=1; dr=1; @(negedge clk);
  if(!iack || !dack || id!==32'h12ad56ef || dd!==32'h12ad56ef) $fatal(1,"RAM byte lanes");
  ir=0; dr=0; @(negedge clk); ia=8192; ir=1; da=8192; dr=1;
  @(negedge clk); if(!ie || !de || iack || dack) $fatal(1,"RAM bounds");
  $display("PASS: instruction/data RAM, byte writes and address errors"); $finish;
 end
endmodule
