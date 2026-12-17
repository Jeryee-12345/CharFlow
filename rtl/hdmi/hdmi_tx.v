`timescale 1ns/1ps
module hdmi_tx(input wire clk_pix,clk_ser,rst_pix_n,rst_ser_n,
 input wire [23:0] rgb,input wire de,hs,vs,
 output wire clk_p,clk_n,output wire [2:0] data_p,data_n);
 wire [9:0] blue,green,red;
 tmds_encoder b(clk_pix,rst_pix_n,rgb[7:0],{vs,hs},de,blue);
 tmds_encoder g(clk_pix,rst_pix_n,rgb[15:8],2'b0,de,green);
 tmds_encoder r(clk_pix,rst_pix_n,rgb[23:16],2'b0,de,red);
 // Serializers use only the locally synchronized serial-domain reset.
 // Pixel encoders already hold defined control symbols while pixel reset is low.
 wire srst_n=rst_ser_n;
 tmds_serializer sb(clk_pix,clk_ser,srst_n,blue,data_p[0],data_n[0]);
 tmds_serializer sg(clk_pix,clk_ser,srst_n,green,data_p[1],data_n[1]);
 tmds_serializer sr(clk_pix,clk_ser,srst_n,red,data_p[2],data_n[2]);
 tmds_serializer sc(clk_pix,clk_ser,srst_n,10'b0000011111,clk_p,clk_n);
endmodule
