`timescale 1ns/1ps
// Two metadata stages match the existing character RAM + font ROM pipeline.
module cursor_overlay #(parameter integer BLINK_CYCLES=12600000)(
 input wire clk_pix,rst_n,input wire [13:0] cursor_state,
 input wire [11:0] cell_addr,input wire [3:0] glyph_row,
 input wire [23:0] text_rgb,input wire text_de,output wire [23:0] rgb);
 localparam integer CW=(BLINK_CYCLES<=1) ? 1 : $clog2(BLINK_CYCLES);
 reg [CW-1:0] count;
 reg visible;
 reg [13:0] previous_state;
 reg [11:0] addr1,addr2;
 reg [3:0] row1,row2;
 wire underline=text_de && cursor_state[12] && cursor_state[11:0]<2400 &&
   (!cursor_state[13] || visible) && addr2==cursor_state[11:0] && row2>=14;
 assign rgb=underline ? 24'hffffff : text_rgb;
 always @(posedge clk_pix or negedge rst_n) begin
  if(!rst_n) begin
   count<=0; visible<=1; previous_state<=0;
   addr1<=0; addr2<=0; row1<=0; row2<=0;
  end else begin
   addr1<=cell_addr; addr2<=addr1; row1<=glyph_row; row2<=row1;
   previous_state<=cursor_state;
   if(cursor_state!=previous_state) begin count<=0; visible<=1; end
   else if(count==BLINK_CYCLES-1) begin count<=0; visible<=~visible; end
   else count<=count+1'b1;
  end
 end
endmodule
