`timescale 1ns / 1ps
module fnd_controller(input clk,input [3:0] d3,d2,d1,d0,
 input blank,input colon_on,output reg [6:0] seg=7'h7f,
 output dp,output reg [3:0] an=4'hf);
 reg [16:0] scan=0;
 reg [3:0] value;
 always @(posedge clk) scan<=scan+1;
 always @* begin
  case(scan[16:15])
   0:begin an=4'b1110;value=d0;end
   1:begin an=4'b1101;value=d1;end
   2:begin an=4'b1011;value=d2;end
   default:begin an=4'b0111;value=d3;end
  endcase
  if(blank) an=4'b1111;
  case(value)
   0:seg=7'b1000000;1:seg=7'b1111001;2:seg=7'b0100100;
   3:seg=7'b0110000;4:seg=7'b0011001;5:seg=7'b0010010;
   6:seg=7'b0000010;7:seg=7'b1111000;8:seg=7'b0000000;
   9:seg=7'b0010000;
   4'hA:seg=7'b1111110;4'hB:seg=7'b1111101;
   4'hC:seg=7'b1111011;4'hD:seg=7'b1110111;
   default:seg=7'b1111111;
  endcase
 end
 assign dp=(colon_on && scan[16:15]==2'd2)?1'b0:1'b1;
endmodule
