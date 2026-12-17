`timescale 1ns/1ps
module apb_decode(input wire PSEL,input wire [31:0] PADDR,
 output wire uart_sel,text_sel,input wire [31:0] uart_data,text_data,
 input wire uart_ready,text_ready,uart_error,text_error,
 output wire [31:0] PRDATA,output wire PREADY,PSLVERR);
 wire uart_hit=PADDR[31:12]==20'h40000;
 wire text_hit=PADDR[31:12]==20'h40001;
 assign uart_sel=PSEL && uart_hit; assign text_sel=PSEL && text_hit;
 assign PRDATA=uart_hit ? uart_data : text_hit ? text_data : 32'b0;
 assign PREADY=uart_hit ? uart_ready : text_hit ? text_ready : 1'b1;
 assign PSLVERR=PSEL && (uart_hit ? uart_error : text_hit ? text_error : 1'b1);
endmodule
