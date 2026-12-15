`timescale 1ns / 1ps
// SG90 class servo: 50Hz, 1ms=closed, 2ms=open (adjust as needed)
module servo_pwm(input clk,input door_open,output pwm);
 reg [20:0] cnt=0;
 always @(posedge clk) begin
  if(cnt==1_999_999) cnt<=0;
  else cnt<=cnt+1;
 end
 assign pwm=(cnt<(door_open?200_000:100_000));
endmodule
