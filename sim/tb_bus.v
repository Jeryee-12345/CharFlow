`timescale 1ns/1ps
module tb_bus;
 reg clk=0,rst=1,cyc=0,stb=0,we=0; reg [29:0] addr=0;
 reg [31:0] wd=0; reg [3:0] sel=15;
 wire ack,err; wire [31:0] rd; wire ps,pe,pw; wire [31:0] pa,pd;
 reg [31:0] response=32'h12345678; reg ready=0,error=0;
 integer count=0,i;
 always #5 clk=~clk;
 wishbone_apb bridge(clk,rst,cyc,stb,we,addr,wd,sel,ack,err,rd,ps,pe,pw,pa,pd,response,ready,error);
 always @(posedge clk) if(ps && pe && ready) count=count+1;
 task request; input [3:0] mask;
 begin @(negedge clk); cyc=1; stb=1; we=1; addr=30'h10000401; wd=32'h55; sel=mask; end endtask
 task finish_request;
 begin @(negedge clk); cyc=0; stb=0; ready=0; error=0; repeat(2) @(negedge clk); end endtask
 initial begin
  #1 rst=0; #1 rst=1;
  request(15); @(negedge clk); #1;
  if(!ps || pe || pa!=32'h40001004 || pd!=32'h55 || !pw) $fatal(1,"APB setup");
  @(negedge clk); #1; if(!ps || !pe || ack || err) $fatal(1,"APB access");
  repeat(4) begin @(negedge clk); #1; if(!ps || !pe || ack || count) $fatal(1,"wait"); end
  ready=1; #1; if(!ack || err || rd!=response) $fatal(1,"completion");
  finish_request(); if(count!=1) $fatal(1,"duplicate completion");
  request(15); wait(pe); @(negedge clk); error=1; ready=1; #1;
  if(!err || ack) $fatal(1,"APB error"); finish_request();
  request(1); @(negedge clk); #1; if(!err || ps) $fatal(1,"partial MMIO"); finish_request();
  $display("PASS: Wishbone/APB setup, waits, errors and single completion"); $finish;
 end
endmodule
