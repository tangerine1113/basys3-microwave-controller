`timescale 1ns / 1ps
module motor_pwm(input clk,input enable,input [1:0] speed,output pwm);
 reg [12:0] cnt=0;
 always @(posedge clk) if(cnt==4999) cnt<=0; else cnt<=cnt+1;
 wire [12:0] duty=(speed==0)?1250:(speed==1)?2500:(speed==2)?3750:4500;
 assign pwm=enable&&(cnt<duty);
endmodule
