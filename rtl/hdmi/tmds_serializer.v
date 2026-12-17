`timescale 1ns/1ps
// FCLK=5*PCLK, DDR 10:1. Gowin OSER10 emits D0 first.
module tmds_serializer(input wire clk_pix,clk_ser,rst_n,input wire [9:0] symbol,
 output wire out_p,out_n);
 wire serial;
`ifdef CHARFLOW_SIM
 // Functional DDR model only; not an electrical or vendor timing model.
 reg [9:0] holding=0,shift=0;
 reg generation=0,seen=0,serial_bit=0;
 always @(posedge clk_pix or negedge rst_n) begin
  if(!rst_n) begin holding<=0; generation<=0; end
  else begin holding<=symbol; generation<=~generation; end
 end
 always @(posedge clk_ser or negedge clk_ser or negedge rst_n) begin
  if(!rst_n) begin shift<=0; serial_bit<=0; seen<=0; end
  else if(generation!=seen) begin
   shift<=holding>>1; serial_bit<=holding[0]; seen<=generation;
  end else begin shift<=shift>>1; serial_bit<=shift[0]; end
 end
 assign serial=serial_bit;
 assign out_p=serial; assign out_n=~serial;
`else
 // Keep a local reset release chain beside each high-speed output primitive.
 // Prevent merging the lane copies into a single long reset route.
 (* syn_preserve=1, syn_keep=1, ASYNC_REG="TRUE" *) reg [1:0] local_reset;
 always @(posedge clk_ser or negedge rst_n)
  if(!rst_n) local_reset<=0; else local_reset<={local_reset[0],1'b1};
 OSER10 #(.GSREN("false"),.LSREN("true")) ser(
 .PCLK(clk_pix),.FCLK(clk_ser),.RESET(!local_reset[1]),.Q(serial),
 .D0(symbol[0]),.D1(symbol[1]),.D2(symbol[2]),.D3(symbol[3]),.D4(symbol[4]),
 .D5(symbol[5]),.D6(symbol[6]),.D7(symbol[7]),.D8(symbol[8]),.D9(symbol[9]));
 TLVDS_OBUF obuf(.I(serial),.O(out_p),.OB(out_n));
`endif
endmodule
