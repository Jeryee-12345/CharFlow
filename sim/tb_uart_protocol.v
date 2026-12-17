`timescale 1ns/1ps
module tb_uart_protocol;
 reg clk=0,rst=1,rx=1;
 wire [7:0] data; wire valid,error;
 integer n=0,errors=0;
 reg [7:0] expected[0:5];
 always #5 clk=~clk;
 uart_rx #(.CLK_HZ(1000000),.BAUD(10000)) dut(clk,rst,rx,data,valid,error);
 always @(posedge clk) begin
  if(error) errors=errors+1;
  if(valid) begin
   if(n>=6 || data!==expected[n]) $fatal(1,"UART protocol index %0d data %h",n,data);
   n=n+1;
  end
 end
 task send;
 input [7:0] value; input integer clocks_per_bit; integer b;
 begin
  rx=0; repeat(clocks_per_bit) @(negedge clk);
  for(b=0;b<8;b=b+1) begin rx=value[b]; repeat(clocks_per_bit) @(negedge clk); end
  rx=1; repeat(clocks_per_bit) @(negedge clk);
 end endtask
 initial begin
  expected[0]=0; expected[1]=255; expected[2]=85; expected[3]=170; expected[4]=1; expected[5]=254;
  #1 rst=0; #1 rst=1;
  @(negedge clk); rx=0; repeat(20) @(negedge clk); rx=1; repeat(200) @(negedge clk);
  if(n) $fatal(1,"false start");
  send(0,100); send(255,100); send(85,100); send(170,100);
  send(1,98); send(254,102); repeat(100) @(negedge clk);
  if(n!=6 || errors) $fatal(1,"UART receive totals");
  $display("PASS: false starts, back-to-back UART frames and baud tolerance"); $finish;
 end
endmodule
