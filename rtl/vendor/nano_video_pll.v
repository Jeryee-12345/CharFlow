`timescale 1ns/1ps
// Authored wrapper, no vendor-generated source redistributed.
// rPLL: 27/(2+1)*(13+1)=126 MHz; VCO=126*8=1008 MHz.
module nano_video_pll(input wire clkin,reset,output wire clkout,locked);
 rPLL #(.FCLKIN("27"),.IDIV_SEL(2),.FBDIV_SEL(13),.ODIV_SEL(8),
 .DYN_IDIV_SEL("false"),.DYN_FBDIV_SEL("false"),.DYN_ODIV_SEL("false"),
 .CLKFB_SEL("internal"),.DEVICE("GW2AR-18C")) pll(
 .CLKIN(clkin),.RESET(reset),.RESET_P(1'b0),.CLKFB(1'b0),
 .FBDSEL(6'b0),.IDSEL(6'b0),.ODSEL(6'b0),.PSDA(4'b0),.DUTYDA(4'b1000),.FDLY(4'b0),
 .CLKOUT(clkout),.LOCK(locked),.CLKOUTP(),.CLKOUTD(),.CLKOUTD3());
endmodule
