`timescale 1ns/1ps
// Bundled-data toggle handshake. Coalesce changes while a snapshot is in flight.
// Both domains must share reset assertion. held_state stays fixed until ack.
module cursor_cdc(input wire clk_sys,rst_sys_n,clk_pix,rst_pix_n,
 input wire [13:0] cursor_state_sys,output reg [13:0] cursor_state_pix);
 reg [13:0] held_state;
 reg request,acknowledge,seen_request;
 (* ASYNC_REG="TRUE" *) reg ack_meta,ack_sync;
 (* ASYNC_REG="TRUE" *) reg req_meta,req_sync;
 always @(posedge clk_sys or negedge rst_sys_n) begin
  if(!rst_sys_n) begin held_state<=0; request<=0; ack_meta<=0; ack_sync<=0; end
  else begin
   ack_meta<=acknowledge; ack_sync<=ack_meta;
   if(request==ack_sync && held_state!=cursor_state_sys) begin
    held_state<=cursor_state_sys; request<=~request;
   end
  end
 end
 always @(posedge clk_pix or negedge rst_pix_n) begin
  if(!rst_pix_n) begin
   req_meta<=0; req_sync<=0; seen_request<=0; acknowledge<=0; cursor_state_pix<=0;
  end else begin
   req_meta<=request; req_sync<=req_meta;
   if(req_sync!=seen_request) begin
    cursor_state_pix<=held_state;
    seen_request<=req_sync; acknowledge<=req_sync;
   end
  end
 end
endmodule
