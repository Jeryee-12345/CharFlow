`timescale 1ns/1ps
module tb_text_renderer;
 reg clk=0,wclk=0,rst=1,we=0; reg [11:0] wa=0; reg [7:0] wd=0;
 reg [9:0] x=0,y=0; reg de=0,hs=1,vs=1,bars_mode=0;
 wire [11:0] ra; wire [7:0] ch,fc,gd; wire [3:0] fr;
 wire [23:0] rgb,bars,trgb; wire ode,ohs,ovs,tde,ths,tvs;
 reg [7:0] reference_font[0:2047];
 integer i,j,ex,ey,cell_index,char_code; reg [23:0] expected;
 always #5 clk=~clk;
 always #7 wclk=~wclk;
 text_ram ram(wclk,we,wa,wd,clk,ra,ch);
 font_rom font(clk,fc,fr,gd);
 text_renderer renderer(clk,rst,x,y,de,hs,vs,ch,gd,ra,fc,fr,trgb,tde,ths,tvs);
 color_bars cb(x,de,bars);
 video_mux mux(clk,rst,bars_mode,bars,trgb,tde,ths,tvs,rgb,ode,ohs,ovs);
 initial begin
  $readmemh("assets/font8x16.hex",reference_font);
  // Independently known source A row: 0x0c LSB-left -> 0x30 MSB-left.
  if(reference_font[65*16]!==8'h30 || reference_font[32*16]!==0) $fatal(1,"font asset");
  #1 rst=0;
  for(i=0;i<2400;i=i+1) begin
   @(negedge wclk); we=1; wa=i; wd=(i%2) ? 66 : 65;
  end
  @(negedge wclk); we=0;
  @(negedge clk); rst=1;
  for(i=0;i<800*525+2;i=i+1) begin
   x=i%800; y=(i/800)%525; de=(x<640 && y<480); hs=!(x>=656 && x<752); vs=!(y>=490 && y<492);
   bars_mode=(i<1000);
   @(posedge clk); #1;
   if(i>=1) begin
    j=i-1; ex=j%800; ey=(j/800)%525;
    if(ode!==(ex<640 && ey<480) || ohs!==!(ex>=656 && ex<752) || ovs!==!(ey>=490 && ey<492)) $fatal(1,"sync %0d",j);
    expected=0;
    if(ex<640 && ey<480) begin
     cell_index=(ey/16)*80+ex/8; char_code=(cell_index%2)?66:65;
     if(reference_font[char_code*16+ey%16][7-ex%8]) expected=24'hffffff;
     if(j<1000) case(ex/80)
      0:expected=24'hffffff; 1:expected=24'hffff00; 2:expected=24'h00ffff; 3:expected=24'h00ff00;
      4:expected=24'hff00ff; 5:expected=24'hff0000; 6:expected=24'h0000ff; default:expected=0;
     endcase
    end
    if(rgb!==expected) $fatal(1,"pixel %0d,%0d got %h expected %h",ex,ey,rgb,expected);
   end
   @(negedge clk);
  end
  $display("PASS: dual-clock character RAM, font, full-frame renderer and mode alignment"); $finish;
 end
endmodule
