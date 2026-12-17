`timescale 1ns/1ps
// 8N1 receiver. Integer clock divisor rounded to nearest baud.
module uart_rx #(parameter integer CLK_HZ=27000000, BAUD=115200)(
 input wire clk, rst_n, rx, output reg [7:0] data, output reg valid, frame_error);
 localparam integer DIV=(CLK_HZ+BAUD/2)/BAUD;
 localparam integer CW=(DIV<2)?1:$clog2(DIV+1);
 reg sync1, sync2;
 reg [CW-1:0] count;
 reg [3:0] bit_index;
 reg [7:0] shift;
 reg [1:0] state;
 localparam IDLE=0, START=1, DATA=2, STOP=3;
 always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin sync1<=1; sync2<=1; end
  else begin sync1<=rx; sync2<=sync1; end
 end
 always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin state<=IDLE; count<=0; bit_index<=0; shift<=0; data<=0; valid<=0; frame_error<=0; end
  else begin
   valid<=0; frame_error<=0;
   case(state)
    IDLE: if (!sync2) begin count<=DIV/2-1; state<=START; end
    START: if (count!=0) count<=count-1'b1;
           else if (sync2) state<=IDLE;
           else begin count<=DIV-1; bit_index<=0; state<=DATA; end
    DATA: if (count!=0) count<=count-1'b1;
          else begin shift[bit_index]<=sync2; count<=DIV-1;
           if (bit_index==7) state<=STOP; else bit_index<=bit_index+1'b1; end
    STOP: if (count!=0) count<=count-1'b1;
          else begin if (sync2) begin data<=shift; valid<=1; end else frame_error<=1; state<=IDLE; end
    default: state<=IDLE;
   endcase
  end
 end
endmodule
