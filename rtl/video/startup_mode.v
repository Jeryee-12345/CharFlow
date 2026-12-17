`timescale 1ns/1ps
// Hold bars for BAR_CYCLES pixel-clock edges after reset release.
module startup_mode #(
    parameter integer PIXEL_HZ = 25175000,
    parameter integer BAR_SECONDS = 5,
    parameter integer BAR_CYCLES = PIXEL_HZ * BAR_SECONDS
) (input wire clk_pix, input wire rst_n, output reg show_bars);
    localparam integer COUNT_WIDTH = (BAR_CYCLES <= 1) ? 1 : $clog2(BAR_CYCLES);
    reg [COUNT_WIDTH-1:0] count;
    always @(posedge clk_pix or negedge rst_n) begin
        if (!rst_n) begin count <= 0; show_bars <= 1'b1; end
        else if (show_bars) begin
            if (BAR_CYCLES <= 1 || count == BAR_CYCLES - 1)
                show_bars <= 1'b0;
            else count <= count + 1'b1;
        end
    end
endmodule
