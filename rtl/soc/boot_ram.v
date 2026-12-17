`timescale 1ns/1ps
// 32 KiB unified instruction/data RAM, byte-lane writes, synchronous reads.
module boot_ram #(parameter INIT_FILE="firmware/build/firmware.hex", parameter integer GOWIN_STORAGE=0)(
 input wire clk,rst_n,input wire i_req,input wire [29:0] i_addr,
 output reg i_ack,output reg i_err,output reg [31:0] i_data,
 input wire d_req,d_we,input wire [29:0] d_addr,input wire [31:0] d_wdata,input wire [3:0] d_sel,
 output reg d_ack,output reg d_err,output reg [31:0] d_data);
 generate if(GOWIN_STORAGE) begin: gowin
 wire [31:0] vendor_i_data,vendor_d_data;
 gowin_boot_storage storage(clk,rst_n && i_req && !i_ack && i_addr<8192,i_addr[12:0],vendor_i_data,
 rst_n && d_req && !d_ack && d_addr<8192,d_we,d_addr[12:0],d_wdata,d_sel,vendor_d_data);
 always @* begin i_data=vendor_i_data; d_data=vendor_d_data; end
 end else begin: inferred
 reg [31:0] mem [0:8191];
 integer lane;
 initial if(INIT_FILE!="") $readmemh(INIT_FILE,mem);
 // No reset on RAM/read registers: preserve block-RAM inference.
 always @(posedge clk) begin
  if(rst_n && i_req && !i_ack && i_addr<8192) i_data<=mem[i_addr[12:0]];
 end
 always @(posedge clk) begin
  if(rst_n && d_req && !d_ack && d_addr<8192) begin
   if(d_we) begin
    for(lane=0;lane<4;lane=lane+1)
     if(d_sel[lane]) mem[d_addr[12:0]][lane*8+:8]<=d_wdata[lane*8+:8];
   end else d_data<=mem[d_addr[12:0]];
  end
 end
 end endgenerate
 always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin i_ack<=0; i_err<=0; d_ack<=0; d_err<=0; end
  else begin
   i_ack<=i_req && !i_ack && !i_err && i_addr<8192;
   i_err<=i_req && !i_ack && !i_err && i_addr>=8192;
   d_ack<=d_req && !d_ack && !d_err && d_addr<8192;
   d_err<=d_req && !d_ack && !d_err && d_addr>=8192;
  end
 end
endmodule
