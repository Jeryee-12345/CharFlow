`timescale 1ns/1ps
module tb_decode;
 reg sel=0; reg [31:0] addr=0;
 wire us,ts,ready,error; wire [31:0] rd;
 reg ur=1,tr=1,ue=0,te=0;
 apb_decode dut(sel,addr,us,ts,32'h11111111,32'h22222222,ur,tr,ue,te,rd,ready,error);
 initial begin
  sel=1; addr=32'h40000000; #1; if(!us || ts || rd!=32'h11111111 || !ready || error) $fatal(1,"uart decode");
  addr=32'h40001000; #1; if(us || !ts || rd!=32'h22222222 || !ready || error) $fatal(1,"text decode");
  tr=0; #1; if(ready) $fatal(1,"ready route"); tr=1; te=1; #1; if(!error) $fatal(1,"error route");
  addr=32'h50000000; #1; if(us || ts || rd!=0 || !ready || !error) $fatal(1,"unmapped");
  sel=0; #1; if(us || ts || error) $fatal(1,"idle");
  $display("PASS: APB peripheral decode and unmapped response"); $finish;
 end
endmodule
