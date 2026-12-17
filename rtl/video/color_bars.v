`timescale 1ns/1ps
// Eight equal 80-pixel vertical bars, RGB888.
module color_bars(input wire [9:0] x, input wire de, output reg [23:0] rgb);
    always @* begin
        if (!de || x >= 640) rgb = 24'h000000;
        else if (x < 80)  rgb = 24'hffffff;
        else if (x < 160) rgb = 24'hffff00;
        else if (x < 240) rgb = 24'h00ffff;
        else if (x < 320) rgb = 24'h00ff00;
        else if (x < 400) rgb = 24'hff00ff;
        else if (x < 480) rgb = 24'hff0000;
        else if (x < 560) rgb = 24'h0000ff;
        else              rgb = 24'h000000;
    end
endmodule
