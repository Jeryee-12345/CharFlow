`timescale 1ns/1ps
module font_rom #(parameter INIT_FILE="assets/font8x16.hex")(
 input wire clk_pix,input wire [7:0] char_code,input wire [3:0] glyph_row,
 output reg [7:0] glyph_data);
 reg [7:0] mem [0:2047];
 initial $readmemh(INIT_FILE,mem);
 always @(posedge clk_pix) glyph_data<=mem[{char_code[7] ? 7'd32 : char_code[6:0],glyph_row}];
endmodule
