`timescale 1ns/1ps
module tb_system;
 reg clk=0,pclk=0,rst=1,rx=1;
 wire we,overflow; wire [11:0] addr; wire [7:0] data;
 reg [7:0] screen [0:2399];
 localparam [8*20-1:0] NAME1="JIA RONGTIAN 2454311";
 localparam [8*16-1:0] NAME2="WU XUHUI 2450967";
 integer writes=0,i,cycles=0,clears=0,prior_clears;
 always #5 clk=~clk;
 always #7 pclk=~pclk;
 wire [23:0] rgb; wire vde,hs,vs;
 charflow_core #(.SYS_HZ(1000000),.BAUD(10000),.BAR_CYCLES(1000)) dut(
 clk,pclk,rst,rst,rx,rgb,vde,hs,vs,overflow);
 assign we=dut.soc.text_we; assign addr=dut.soc.text_addr; assign data=dut.soc.text_data;
 always @(posedge clk) begin
  cycles=cycles+1;
  if(we) begin if(addr>=2400) $fatal(1,"invalid address"); screen[addr]<=data; writes=writes+1; if(addr==2399) clears=clears+1; end
  if(cycles>2000000) $fatal(1,"system timeout writes=%0d",writes);
 end
 task send; input [7:0] value; integer b;
 begin
  @(negedge clk); rx=0; repeat(100) @(negedge clk);
  for(b=0;b<8;b=b+1) begin rx=value[b]; repeat(100) @(negedge clk); end
  rx=1; repeat(100) @(negedge clk);
 end endtask
 initial begin
  #1 rst=0; repeat(5) @(negedge clk); rst=1;
  wait(writes>=2436); repeat(1000) @(negedge clk);
  for(i=0;i<20;i=i+1)
   if(screen[i]!==NAME1[(20-i)*8-1 -:8]) $fatal(1,"member 1 mismatch at %0d",i);
  for(i=0;i<16;i=i+1)
   if(screen[80+i]!==NAME2[(16-i)*8-1 -:8]) $fatal(1,"member 2 mismatch at %0d",i);
  if(screen[20]!==" " || screen[96]!==" " || screen[160]!==" ")
   $fatal(1,"boot screen padding");
  if(dut.cursor_pix!=={2'b11,12'd160}) $fatal(1,"boot cursor position");
  send("H"); send("i"); repeat(20000) @(negedge clk);
  if(screen[160]!="H" || screen[161]!="i" || overflow) $fatal(1,"UART to screen");
  if(dut.cursor_pix!=={2'b11,12'd162}) $fatal(1,"input cursor position");
  send(27); send("["); send("1"); send("0"); send(";"); send("1"); send("H");
  send("P"); send("o"); send("s"); send(13); send(10);
  send("("); send("1"); send(","); send("5"); send(")");
  prior_clears=clears; send(13); send(10);
  wait(clears>prior_clears);
  send("A"); send("B"); send("C"); send(13); send(10); send(8);
  repeat(20000) @(negedge clk);
  if(screen[320]!="A" || screen[321]!="B" || screen[322]!="C" || dut.cursor_pix!=={2'b11,12'd323})
   $fatal(1,"cross-line Backspace: RAM=%h,%h,%h cursor=%h overflow=%b",screen[320],screen[321],screen[322],dut.cursor_pix,overflow);
  send(8); repeat(20000) @(negedge clk);
  if(screen[322]!=" " || dut.cursor_pix!=={2'b11,12'd322}) $fatal(1,"second Backspace deletes C");
  // Put a sentinel at screen end; successful Pos must clear it in hardware RAM.
  send(27); send("["); send("3"); send("0"); send(";"); send("1"); send("H"); send("T");
  send(27); send("["); send("7"); send(";"); send("1"); send("H");
  send("P"); send("o"); send("s"); send(13); send(10);
  send("("); send("4"); send(","); send("3"); send(")");
  repeat(20000) @(negedge clk);
  if(dut.cursor_pix==={2'b11,12'd163}) $fatal(1,"must not jump before Enter");
  if(screen[2320]!=="T") $fatal(1,"Pos must not clear before Enter");
  prior_clears=clears; send(13); send(10);
  wait(clears>prior_clears);
  send("Z");
  repeat(20000) @(negedge clk);
  for(i=164;i<2400;i=i+1)
   if(screen[i]!==" ") $fatal(1,"Pos clear remainder at %0d",i);
  if(screen[160]!=="H" || screen[161]!=="i") $fatal(1,"Pos must preserve prefix");
  if(screen[163]!="Z") $fatal(1,"(x,y) coordinate command");
  if(dut.cursor_pix!=={2'b11,12'd164}) $fatal(1,"(x,y) cursor position");
  wait(dut.video.x==24 && dut.video.y==32);
  @(posedge pclk); @(posedge pclk); #1;
  if(!vde || rgb!==24'hffffff) $fatal(1,"visible UART glyph");
  $display("PASS: real VexRiscv boot, firmware greeting and UART to RAM and visible glyph (%0d cycles)",cycles);
  $finish;
 end
endmodule
