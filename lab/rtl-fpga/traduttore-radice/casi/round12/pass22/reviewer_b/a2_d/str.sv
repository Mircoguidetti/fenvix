module s #(parameter MODE="FAST", parameter [31:0] K="AB")(output [7:0] o, output [31:0] k); assign k=K; generate if (MODE=="FAST") assign o=1; else if (MODE=="SLOW") assign o=2; else assign o=3; endgenerate endmodule
module t(input clk, input a, output [7:0] y,e,y1,e1,y2,e2, output [31:0] yk, ek);
s u0(y,yk); s #("SLOW") u1(y1,); s #(.MODE("SLOWER")) u2(y2,); assign e=1; assign e1=2; assign e2=3; assign ek=32'h4142;
endmodule
