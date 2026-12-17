`timescale 1ns/1ps
// RAM synchronous read + font synchronous read: delay metadata by two edges.
module text_renderer(input wire clk_pix,rst_n,input wire [9:0] x,y,
 input wire de,hs,vs,input wire [7:0] char_data,glyph_data,
 output wire [11:0] ram_addr,output wire [7:0] font_char,output wire [3:0] font_row,
 output wire [23:0] rgb,output wire out_de,out_hs,out_vs);
 reg [2:0] bit1,bit2;
 reg [3:0] row1;
 reg [1:0] de_pipe,hs_pipe,vs_pipe;
 assign ram_addr=de ? (({7'b0,y[8:4]} << 6)+({7'b0,y[8:4]} << 4)+{5'b0,x[9:3]}) : 12'd0;
 assign font_char=char_data; assign font_row=row1;
 assign out_de=de_pipe[1]; assign out_hs=hs_pipe[1]; assign out_vs=vs_pipe[1];
 assign rgb=(out_de && glyph_data[7-bit2]) ? 24'hffffff : 24'h0;
 always @(posedge clk_pix or negedge rst_n) begin
  if(!rst_n) begin bit1<=0; bit2<=0; row1<=0; de_pipe<=0; hs_pipe<=3; vs_pipe<=3; end
  else begin
   bit1<=x[2:0]; bit2<=bit1; row1<=y[3:0];
   de_pipe<={de_pipe[0],de}; hs_pipe<={hs_pipe[0],hs}; vs_pipe<={vs_pipe[0],vs};
  end
 end
endmodule
