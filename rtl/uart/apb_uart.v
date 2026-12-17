`timescale 1ns/1ps
module apb_uart(input wire PSEL,PENABLE,PWRITE,input wire [31:0] PADDR,PWDATA,
 output reg [31:0] PRDATA, output wire PREADY, output reg PSLVERR,
 input wire [7:0] fifo_data,input wire empty,full,overflow,
 output wire pop,clear_overflow);
 wire access=PSEL && PENABLE;
 wire data_reg=(PADDR==32'h40000000), status_reg=(PADDR==32'h40000004);
 assign PREADY=1'b1;
 assign pop=access && !PWRITE && data_reg && !empty;
 assign clear_overflow=access && PWRITE && status_reg && PWDATA[2];
 always @* begin
  PRDATA=0; PSLVERR=0;
  if(access) begin
   if(data_reg && !PWRITE) PRDATA=empty ? 32'b0 : {24'b0,fifo_data};
   else if(status_reg) begin if(!PWRITE) PRDATA={29'b0,overflow,full,!empty}; end
   else PSLVERR=1;
  end
 end
endmodule
