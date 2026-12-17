create_clock -name clk27 -period 37.037 [get_ports {I_clk}]
# Gowin derives rPLL and CLKDIV clocks. Review generated clocks in the report.
# System/pixel crossings use RAM ports plus the separately constrained cursor handshake.
# Do not blanket-cut timing paths: verify generated clock names and CDC first.
