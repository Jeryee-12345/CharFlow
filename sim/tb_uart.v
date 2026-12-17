`timescale 1ns/1ps
module tb_uart;
 reg clk=0,rst=1,rx=1,push=0,pop=0,clear=0;
 reg [7:0] input_data=0;
 wire [7:0] received,out; wire valid,frame_error,empty,full,overflow;
 integer got=0,errors=0,i;
 always #5 clk=~clk;
 uart_rx #(.CLK_HZ(1000),.BAUD(100)) dut(clk,rst,rx,received,valid,frame_error);
 uart_fifo #(.DEPTH(2),.AW(1)) fifo(clk,rst,input_data,push,pop,clear,out,empty,full,overflow);
 always @(posedge clk) begin if(valid) begin if(received!==8'ha5) $fatal(1,"RX data"); got=got+1; end if(frame_error) errors=errors+1; end
 task bit_time; input b; begin rx=b; repeat(10) @(negedge clk); end endtask
 task send; input stop_bit; begin bit_time(0); for(i=0;i<8;i=i+1) bit_time((8'ha5 >> i)&1); bit_time(stop_bit); rx=1; repeat(3) @(negedge clk); end endtask
 task put; input [7:0] d; begin @(negedge clk); push=1; input_data=d; @(negedge clk); push=0; end endtask
 initial begin
  #1 rst=0; #1 rst=1;
  send(1); send(0); repeat(15) @(negedge clk);
  if(got!=1 || errors!=1) $fatal(1,"RX counts %0d %0d",got,errors);
  put(1); put(2); if(!full || out!=1) $fatal(1,"fifo fill");
  put(3); if(!overflow || out!=1) $fatal(1,"overflow");
  @(negedge clk); pop=1; push=1; input_data=4; @(negedge clk); pop=0; push=0;
  if(!full || out!=2) $fatal(1,"simultaneous");
  @(negedge clk); pop=1; @(negedge clk); pop=0; if(out!=4) $fatal(1,"fifo order");
  @(negedge clk); pop=1; clear=1; @(negedge clk); pop=0; clear=0;
  if(!empty || overflow) $fatal(1,"fifo empty or clear");
  $display("PASS: UART receive, framing and FIFO"); $finish;
 end
endmodule
