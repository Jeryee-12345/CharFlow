`timescale 1ns/1ps
module tb_video;
    reg clk = 0, rst_n = 1;
    always #5 clk = ~clk;
    wire [9:0] x, y;
    wire de, hs, vs, show_bars;
    wire [23:0] rgb;
    video_timing timing(clk, rst_n, x, y, de, hs, vs);
    startup_mode #(.BAR_CYCLES(4)) startup(clk, rst_n, show_bars);
    color_bars bars(x, de, rgb);
    integer i, ex, ey;
    reg [23:0] expected;
    initial begin
        #1; rst_n = 0; #1;
        if (x !== 0 || y !== 0 || show_bars !== 1) $fatal(1, "reset");
        @(negedge clk); rst_n = 1;
        for (i = 0; i < 800*525; i = i + 1) begin
            ex = i % 800; ey = i / 800;
            #1;
            if (x !== ex || y !== ey || de !== ((ex < 640) && (ey < 480)) ||
                hs !== !((ex >= 656) && (ex < 752)) ||
                vs !== !((ey >= 490) && (ey < 492)))
                $fatal(1, "timing at %0d,%0d", ex, ey);
            if (show_bars !== (i < 4)) $fatal(1, "startup at %0d", i);
            if (ey >= 480 || ex >= 640) expected = 24'h000000;
            else case (ex / 80)
                0: expected = 24'hffffff; 1: expected = 24'hffff00;
                2: expected = 24'h00ffff; 3: expected = 24'h00ff00;
                4: expected = 24'hff00ff; 5: expected = 24'hff0000;
                6: expected = 24'h0000ff; default: expected = 24'h000000;
            endcase
            if (rgb !== expected) $fatal(1, "color at %0d,%0d", ex, ey);
            @(posedge clk); #1; @(negedge clk);
        end
        if (x !== 0 || y !== 0) $fatal(1, "frame wrap");
        rst_n = 0; #1;
        if (show_bars !== 1) $fatal(1, "restart reset");
        $display("PASS: frame timing, bars, startup and reset");
        $finish;
    end
endmodule
