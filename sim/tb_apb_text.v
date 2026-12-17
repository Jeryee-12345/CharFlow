`timescale 1ns/1ps
module tb_apb_text;
 reg clk=0, rst=1, sel=0, enable=0, write=0;
 reg [31:0] addr=0, data=0;
 wire [31:0] rdata; wire ready, err, we; wire [11:0] wa; wire [7:0] wd;
 wire [13:0] cursor_state;
 reg [31:0] last_read;
 integer writes=0;
 always #5 clk=~clk;
 apb_text dut(clk,rst,sel,enable,write,addr,data,rdata,ready,err,wa,wd,we,cursor_state);
 always @(posedge clk) if (we) writes = writes + 1;
 task access;
 input [31:0] a, d; input w, error_expected;
 begin
  @(negedge clk); sel=1; enable=0; addr=a; data=d; write=w;
  #1; if (we) $fatal(1,"write during setup");
  @(negedge clk); enable=1; #1;
  if (!ready || err !== error_expected) $fatal(1,"response %h",a);
  last_read=rdata;
  @(negedge clk); sel=0; enable=0;
 end endtask
 initial begin
  #1 rst=0; #1 rst=1;
  access(32'h40001000,2399,1,0);
  access(32'h40001004,32'h41,1,0);
  if (writes != 1 || wa != 2399 || wd != 8'h41) $fatal(1,"valid write");
  access(32'h40001000,32'h10000000,1,0);
  access(32'h40001004,32'h42,1,1);
  if (writes != 1) $fatal(1,"invalid write");
  access(32'h40001004,0,0,1);
  if(cursor_state!==0) $fatal(1,"cursor reset");
  access(32'h40001008,2399,1,0);
  access(32'h4000100c,32'hffffffff,1,0);
  if(cursor_state!=={2'b11,12'd2399}) $fatal(1,"cursor registers");
  access(32'h40001008,2400,1,1);
  access(32'h40001008,32'h10000000,1,1);
  access(32'h40001008,0,0,0);
  if(last_read!==2399) $fatal(1,"invalid cursor write changed value");
  access(32'h4000100c,0,0,0);
  if(last_read!==3 || writes!=1) $fatal(1,"cursor control or unexpected text write");
  access(32'h40001010,0,0,1);
  @(negedge clk); sel=1; enable=1; write=0; addr=32'h40001000; #1;
  if (rdata !== 32'h10000000) $fatal(1,"index readback");
  $display("PASS: APB text register access and bounds"); $finish;
 end
endmodule
