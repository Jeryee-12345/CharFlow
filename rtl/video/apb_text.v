`timescale 1ns/1ps
// APB offsets: 0 INDEX, 4 DATA, 8 CURSOR_INDEX, 12 CURSOR_CTRL.
module apb_text (
    input wire PCLK, input wire PRESETn, input wire PSEL, input wire PENABLE,
    input wire PWRITE, input wire [31:0] PADDR, input wire [31:0] PWDATA,
    output reg [31:0] PRDATA, output wire PREADY, output reg PSLVERR,
    output wire [11:0] text_addr, output wire [7:0] text_data,
    output wire text_we, output wire [13:0] cursor_state
);
    reg [31:0] index;
    reg [11:0] cursor_index;
    reg [1:0] cursor_ctrl;
    wire access = PSEL && PENABLE;
    wire index_reg = PADDR[31:0] == 32'h40001000;
    wire data_reg = PADDR[31:0] == 32'h40001004;
    wire cursor_reg = PADDR == 32'h40001008;
    wire control_reg = PADDR == 32'h4000100c;
    assign cursor_state = {cursor_ctrl, cursor_index};
    assign PREADY = 1'b1;
    assign text_addr = index[11:0];
    assign text_data = PWDATA[7:0];
    assign text_we = PRESETn && access && PWRITE && data_reg && (index < 2400);
    always @* begin
        PRDATA = 0;
        PSLVERR = 0;
        if (access) begin
            if (index_reg) begin
                if (!PWRITE) PRDATA = index;
            end else if (data_reg && PWRITE) begin
                if (index >= 2400) PSLVERR = 1;
            end else if (cursor_reg) begin
                if (PWRITE) begin
                    if (PWDATA >= 2400) PSLVERR = 1;
                end else PRDATA = {20'b0,cursor_index};
            end else if (control_reg) begin
                if (!PWRITE) PRDATA = {30'b0,cursor_ctrl};
            end else PSLVERR = 1;
        end
    end
    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin index <= 0; cursor_index <= 0; cursor_ctrl <= 0; end
        else if (access && PWRITE) begin
            if (index_reg) index <= PWDATA;
            if (cursor_reg && PWDATA < 2400) cursor_index <= PWDATA[11:0];
            if (control_reg) cursor_ctrl <= PWDATA[1:0];
        end
    end
endmodule
