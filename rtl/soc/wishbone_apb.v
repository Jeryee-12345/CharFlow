`timescale 1ns/1ps
module wishbone_apb(input wire clk,rst_n,input wire cyc,stb,we,
 input wire [29:0] addr,input wire [31:0] wdata,input wire [3:0] sel,
 output wire ack,err,output wire [31:0] rdata,
 output wire PSEL,PENABLE,output reg PWRITE,output reg [31:0] PADDR,PWDATA,
 input wire [31:0] PRDATA,input wire PREADY,PSLVERR);
 localparam IDLE=0,SETUP=1,ACCESS=2,REJECT=3;
 reg [1:0] state;
 assign PSEL=(state==SETUP || state==ACCESS);
 assign PENABLE=(state==ACCESS);
 assign ack=(state==ACCESS && PREADY && !PSLVERR);
 assign err=(state==REJECT)||(state==ACCESS && PREADY && PSLVERR);
 assign rdata=PRDATA;
 always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin state<=IDLE; PWRITE<=0; PADDR<=0; PWDATA<=0; end
  else case(state)
   IDLE: if(cyc && stb) begin
    PADDR<={addr,2'b0}; PWDATA<=wdata; PWRITE<=we;
    // APB peripherals are 32-bit aligned, full-word accesses only.
    if(sel!=4'b1111) state<=REJECT; else state<=SETUP;
   end
   SETUP: state<=ACCESS;
   ACCESS: if(PREADY) state<=IDLE;
   REJECT: state<=IDLE;
   default: state<=IDLE;
  endcase
 end
endmodule
