`timescale 1ns / 1ps
module button_debounce(input clk, input noisy, output reg pulse=0);
 reg s0=0,s1=0,stable=0;
 reg [19:0] cnt=0;
 always @(posedge clk) begin
  s0<=noisy; s1<=s0; pulse<=0;
  if(s1==stable) cnt<=0;
  else if(cnt==999_999) begin
   cnt<=0;stable<=s1;
   if(s1) pulse<=1;
  end else cnt<=cnt+1;
 end
endmodule
