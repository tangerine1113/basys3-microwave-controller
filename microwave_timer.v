`timescale 1ns / 1ps
module microwave_timer(input clk,input reset,input load,input run,
 input [13:0] set_seconds,output reg [13:0] seconds_left=0);
 reg [26:0] divcnt=0;
 always @(posedge clk) begin
  if(reset) begin seconds_left<=0;divcnt<=0;end
  else if(load) begin seconds_left<=set_seconds;divcnt<=0;end
  else if(run) begin
   if(divcnt==99_999_999) begin
    divcnt<=0;
    if(seconds_left!=0) seconds_left<=seconds_left-1;
   end else divcnt<=divcnt+1;
  end
 end
endmodule
