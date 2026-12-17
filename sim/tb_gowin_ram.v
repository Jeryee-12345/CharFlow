`timescale 1ns/1ps
module tb_gowin_ram;
 GSR GSR(1'b1);
 reg clk=0,rst=1,ir=0,dr=0,we=0; reg [29:0] ia=0,da=0;
 reg [31:0] wd=0; reg [3:0] sel=15;
 wire iack,ie,dack,de; wire [31:0] id,dd;
 reg [31:0] image[0:8191]; integer bank,word;
 always #5 clk=~clk;
 boot_ram #(.GOWIN_STORAGE(1)) dut(clk,rst,ir,ia,iack,ie,id,dr,we,da,wd,sel,dack,de,dd);
 initial begin
  $readmemh("firmware/build/firmware.hex",image);
  #1 rst=0; #1 rst=1;
  // Check every initialized word through both ports, independent of generator constants.
  for(word=0;word<8192;word=word+1) begin
   @(negedge clk); ir=1; dr=1; ia=word; da=word;
   @(negedge clk); if(!iack || !dack || id!==image[word] || dd!==image[word]) $fatal(1,"initialization word %0d",word);
   ir=0; dr=0; @(negedge clk);
  end
  // Check initialization and both data ports in all banks.
  for(bank=0;bank<4;bank=bank+1) begin
   @(negedge clk); ir=1; ia=bank*2048; dr=1; da=bank*2048;
   @(negedge clk); if(!iack || !dack || id!==image[bank*2048] || dd!==image[bank*2048]) $fatal(1,"init bank %0d",bank);
   ir=0; dr=0; @(negedge clk);
   dr=1; we=1; wd=32'h12345678; sel=15; @(negedge clk); dr=0; we=0;
   @(negedge clk); dr=1; we=1; wd=32'hdeadbeef; sel=5; @(negedge clk); dr=0; we=0;
   @(negedge clk); ir=1; dr=1; @(negedge clk);
   if(id!==32'h12ad56ef || dd!==32'h12ad56ef) $fatal(1,"byte lanes bank %0d",bank);
   ir=0; dr=0; @(negedge clk);
  end
  $display("PASS: Gowin DPB firmware initialization, bank selection and byte writes"); $finish;
 end
endmodule
