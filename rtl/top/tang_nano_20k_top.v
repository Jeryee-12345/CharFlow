`timescale 1ns/1ps
// Candidate board port mapping from Sipeed examples; actual board not confirmed.
module tang_nano_20k_top(input wire I_clk,I_rst,uart_rx,
 output wire O_tmds_clk_p,O_tmds_clk_n,
 output wire [2:0] O_tmds_data_p,O_tmds_data_n);
 wire cs,cp,cf,rs,rp,rf,overflow,de,hs,vs; wire [23:0] rgb;
 clock_reset clocks(I_clk,I_rst,cs,cp,cf,rs,rp,rf);
`ifdef CHARFLOW_SIM
 localparam GOWIN_STORAGE=0;
`else
 localparam GOWIN_STORAGE=1;
`endif
 charflow_core #(.GOWIN_STORAGE(GOWIN_STORAGE)) core(cs,cp,rs,rp,uart_rx,rgb,de,hs,vs,overflow);
 hdmi_tx hdmi(cp,cf,rp,rf,rgb,de,hs,vs,O_tmds_clk_p,O_tmds_clk_n,O_tmds_data_p,O_tmds_data_n);
endmodule
