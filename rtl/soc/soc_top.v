`timescale 1ns/1ps
module soc_top #(parameter integer CLK_HZ=27000000,BAUD=115200,
 parameter integer GOWIN_STORAGE=0, parameter INIT_FILE="firmware/build/firmware.hex")(
 input wire clk_sys,rst_n,uart_rx_pin,output wire text_we,
 output wire [11:0] text_addr,output wire [7:0] text_data,output wire uart_overflow,
 output wire [13:0] cursor_state);
 wire ic,is,ia,ie,dc,ds,dw,da,de;
 wire [29:0] iad,dad;
 wire [31:0] idata,dwd,drd; wire [3:0] dsel;
 wire ram_ack,ram_err; wire [31:0] ram_data;
 wire apb_ack,apb_err; wire [31:0] apb_data;
 wire ram_hit=dad<8192;
 cpu_wrapper cpu(clk_sys,rst_n,ic,is,iad,ia,ie,idata,dc,ds,dw,dad,dwd,dsel,da,de,drd);
 boot_ram #(.INIT_FILE(INIT_FILE),.GOWIN_STORAGE(GOWIN_STORAGE)) ram(clk_sys,rst_n,ic && is,iad,ia,ie,idata,
 dc && ds && ram_hit,dw,dad,dwd,dsel,ram_ack,ram_err,ram_data);
 assign da=ram_hit ? ram_ack : apb_ack; assign de=ram_hit ? ram_err : apb_err;
 assign drd=ram_hit ? ram_data : apb_data;
 wire psel,pen,pwrite,pready,perror,us,ts,ur,tr,ue,te;
 wire [31:0] paddr,pwdata,prdata,udata,tdata;
 wishbone_apb bridge(clk_sys,rst_n,dc && !ram_hit,ds,dw,dad,dwd,dsel,apb_ack,apb_err,apb_data,
 psel,pen,pwrite,paddr,pwdata,prdata,pready,perror);
 apb_decode decode(psel,paddr,us,ts,udata,tdata,ur,tr,ue,te,prdata,pready,perror);
 wire [7:0] rx_data,fifo_data; wire rx_valid,frame_error,empty,full,pop,clear;
 uart_rx #(.CLK_HZ(CLK_HZ),.BAUD(BAUD)) rx(clk_sys,rst_n,uart_rx_pin,rx_data,rx_valid,frame_error);
 uart_fifo fifo(clk_sys,rst_n,rx_data,rx_valid,pop,clear,fifo_data,empty,full,uart_overflow);
 apb_uart uart(us,pen,pwrite,paddr,pwdata,udata,ur,ue,fifo_data,empty,full,uart_overflow,pop,clear);
 apb_text text(clk_sys,rst_n,ts,pen,pwrite,paddr,pwdata,tdata,tr,te,text_addr,text_data,text_we,cursor_state);
endmodule
