`timescale 1ns/1ps
module tb_apb_uart;
 reg sel=0,en=0,wr=0,empty=0,full=0,overflow=0;
 reg [31:0] addr=0,data=0; reg [7:0] fifo=8'h42;
 wire [31:0] rd; wire ready,err,pop,clear;
 apb_uart dut(sel,en,wr,addr,data,rd,ready,err,fifo,empty,full,overflow,pop,clear);
 initial begin
  sel=1; addr=32'h40000000; #1; if(pop) $fatal(1,"setup pop");
  en=1; #1; if(!ready || err || !pop || rd!=8'h42) $fatal(1,"data read");
  empty=1; fifo=0; #1; if(pop || rd!=0) $fatal(1,"empty read");
  addr=32'h40000004; empty=0; full=1; overflow=1; #1; if(rd!=7) $fatal(1,"status");
  wr=1; data=4; #1; if(!clear || err) $fatal(1,"clear");
  addr=32'h40000000; #1; if(!err || clear) $fatal(1,"invalid write");
  addr=32'h40000008; wr=0; #1; if(!err) $fatal(1,"invalid address");
  $display("PASS: APB UART registers"); $finish;
 end
endmodule
