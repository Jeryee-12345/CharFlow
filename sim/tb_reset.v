`timescale 1ns/1ps
module tb_reset;
 reg clk=0,arst=1; wire rst;
 always #5 clk=~clk;
 reset_sync dut(clk,arst,rst);
 initial begin
  #1 arst=0; #1; if(rst!==0) $fatal(1,"async assert");
  #1 arst=1; @(posedge clk); #1; if(rst!==0) $fatal(1,"early release");
  @(posedge clk); #1; if(rst!==1) $fatal(1,"release");
  #1 arst=0; #1; if(rst!==0) $fatal(1,"reassert");
  $display("PASS: asynchronous assertion and synchronous reset release"); $finish;
 end
endmodule
