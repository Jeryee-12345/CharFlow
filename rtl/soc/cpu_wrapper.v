`timescale 1ns/1ps
// Unmodified VexRiscv_Min core, classic Wishbone word-addressed buses.
module cpu_wrapper(input wire clk,rst_n,
 output wire i_cyc,i_stb,output wire [29:0] i_addr,input wire i_ack,i_err,input wire [31:0] i_data,
 output wire d_cyc,d_stb,d_we,output wire [29:0] d_addr,output wire [31:0] d_wdata,
 output wire [3:0] d_sel,input wire d_ack,d_err,input wire [31:0] d_rdata);
 VexRiscv cpu(.clk(clk),.reset(!rst_n),.externalResetVector(32'b0),
 .timerInterrupt(1'b0),.softwareInterrupt(1'b0),.externalInterruptArray(32'b0),
 .iBusWishbone_CYC(i_cyc),.iBusWishbone_STB(i_stb),.iBusWishbone_ADR(i_addr),
 .iBusWishbone_ACK(i_ack),.iBusWishbone_ERR(i_err),.iBusWishbone_DAT_MISO(i_data),
 .iBusWishbone_WE(),.iBusWishbone_DAT_MOSI(),.iBusWishbone_SEL(),.iBusWishbone_CTI(),.iBusWishbone_BTE(),
 .dBusWishbone_CYC(d_cyc),.dBusWishbone_STB(d_stb),.dBusWishbone_WE(d_we),
 .dBusWishbone_ADR(d_addr),.dBusWishbone_DAT_MOSI(d_wdata),.dBusWishbone_SEL(d_sel),
 .dBusWishbone_ACK(d_ack),.dBusWishbone_ERR(d_err),.dBusWishbone_DAT_MISO(d_rdata),
 .dBusWishbone_CTI(),.dBusWishbone_BTE());
endmodule
