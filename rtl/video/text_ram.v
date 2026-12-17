`timescale 1ns/1ps
// Independent clock ports; same-address cross-clock read/write is undefined.
module text_ram(input wire wr_clk,wr_en,input wire [11:0] wr_addr,input wire [7:0] wr_data,
 input wire rd_clk,input wire [11:0] rd_addr, output reg [7:0] rd_data);
 reg [7:0] mem [0:2399];
 always @(posedge wr_clk) if(wr_en && wr_addr<2400) mem[wr_addr]<=wr_data;
 always @(posedge rd_clk) if(rd_addr<2400) rd_data<=mem[rd_addr]; else rd_data<=0;
endmodule
