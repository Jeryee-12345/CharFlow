`timescale 1ns/1ps
module tb_clock;
`ifdef GOWIN_PRIMITIVES
 GSR GSR(1'b1);
`endif
 reg reference=0,button=0;
 wire cs,cp,cf,rs,rp,rf;
 realtime start_time,period;
 always #18.518519 reference=~reference;
 clock_reset dut(reference,button,cs,cp,cf,rs,rp,rf);
 initial begin
  #1 button=1; #100 button=0;
  wait(rs && rp && rf);
  @(posedge cp); start_time=$realtime; @(posedge cp); period=$realtime-start_time;
  if(period<39.66 || period>39.70) $fatal(1,"pixel period %f",period);
  @(posedge cf); start_time=$realtime; @(posedge cf); period=$realtime-start_time;
  if(period<7.92 || period>7.95) $fatal(1,"serial period %f",period);
  #1 button=1; #1;
  if(rs!==0 || rp!==0 || rf!==0) $fatal(1,"clock reset assertion");
  $display("PASS: clock frequencies, PLL/reset startup and reset assertion"); $finish;
 end
 initial begin #2000000 $fatal(1,"clock startup timeout"); end
endmodule
