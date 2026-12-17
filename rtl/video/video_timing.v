`timescale 1ns/1ps
// 640x480 VGA timing, negative sync polarity. Coordinates include blanking.
module video_timing (
    input wire clk_pix, input wire rst_n,
    output reg [9:0] x, output reg [9:0] y,
    output wire de, output wire hs, output wire vs
);
    assign de = (x < 640) && (y < 480);
    assign hs = !((x >= 656) && (x < 752));
    assign vs = !((y >= 490) && (y < 492));
    always @(posedge clk_pix or negedge rst_n) begin
        if (!rst_n) begin x <= 0; y <= 0; end
        else if (x == 799) begin
            x <= 0;
            if (y == 524) y <= 0;
            else y <= y + 1'b1;
        end else x <= x + 1'b1;
    end
endmodule
