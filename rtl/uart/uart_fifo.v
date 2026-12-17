`timescale 1ns/1ps
// Full with simultaneous read accepts a new byte, preserving FIFO occupancy.
module uart_fifo #(parameter integer DEPTH=16, parameter integer AW=$clog2(DEPTH))(
 input wire clk,rst_n, input wire [7:0] in_data, input wire push,pop,clear_overflow,
 output wire [7:0] out_data, output wire empty,full, output reg overflow);
 reg [7:0] mem [0:DEPTH-1];
 reg [AW-1:0] rd,wr;
 reg [AW:0] count;
 wire take = pop && !empty;
 wire put = push && (!full || take);
 assign empty=(count==0); assign full=(count==DEPTH);
 assign out_data=empty ? 8'b0 : mem[rd];
 always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin rd<=0; wr<=0; count<=0; overflow<=0; end
  else begin
   if(clear_overflow) overflow<=0;
   if(push && !put) overflow<=1;
   if(take) begin if(rd==DEPTH-1) rd<=0; else rd<=rd+1'b1; end
   if(put) begin mem[wr]<=in_data; if(wr==DEPTH-1) wr<=0; else wr<=wr+1'b1; end
   case({put,take}) 2'b10: count<=count+1'b1; 2'b01: count<=count-1'b1; default: count<=count; endcase
  end
 end
endmodule
