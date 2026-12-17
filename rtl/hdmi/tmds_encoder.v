`timescale 1ns/1ps
// DVI TMDS encoder, one registered symbol per pixel clock.
module tmds_encoder(input wire clk_pix,rst_n,input wire [7:0] data,
 input wire [1:0] control,input wire de,output reg [9:0] symbol);
 function [8:0] transition_code;
  input [7:0] d;
  integer bit_no;
  reg [3:0] n;
  reg invert;
  reg [8:0] q;
  begin
   n=0;
   for(bit_no=0;bit_no<8;bit_no=bit_no+1) n=n+d[bit_no];
   invert=(n>4)||((n==4)&&!d[0]);
   q[0]=d[0];
   for(bit_no=1;bit_no<8;bit_no=bit_no+1)
    q[bit_no]=invert ? ~(q[bit_no-1]^d[bit_no]) : (q[bit_no-1]^d[bit_no]);
   q[8]=!invert;
   transition_code=q;
  end
 endfunction
 function signed [5:0] code_balance;
  input [7:0] q;
  integer bit_no;
  reg [3:0] n;
  begin
   n=0;
   for(bit_no=0;bit_no<8;bit_no=bit_no+1) n=n+q[bit_no];
   code_balance=$signed({1'b0,n,1'b0})-6'sd8;
  end
 endfunction
 wire [8:0] qm=transition_code(data);
 wire signed [5:0] balance=code_balance(qm[7:0]);
 reg signed [5:0] disparity;
 always @(posedge clk_pix or negedge rst_n) begin
  if(!rst_n) begin symbol<=10'b1101010100; disparity<=0; end
  else if(!de) begin
   disparity<=0;
   case(control)
    0: symbol<=10'b1101010100; 1: symbol<=10'b0010101011;
    2: symbol<=10'b0101010100; 3: symbol<=10'b1010101011;
   endcase
  end else if(disparity==0 || balance==0) begin
   symbol<={~qm[8],qm[8],qm[8] ? qm[7:0] : ~qm[7:0]};
   if(qm[8]) disparity<=disparity+balance; else disparity<=disparity-balance;
  end else if((disparity>0 && balance>0)||(disparity<0 && balance<0)) begin
   symbol<={1'b1,qm[8],~qm[7:0]};
   disparity<=disparity-balance+(qm[8] ? 6'sd2 : 6'sd0);
  end else begin
   symbol<={1'b0,qm[8],qm[7:0]};
   disparity<=disparity+balance-(qm[8] ? 6'sd0 : 6'sd2);
  end
 end
endmodule
