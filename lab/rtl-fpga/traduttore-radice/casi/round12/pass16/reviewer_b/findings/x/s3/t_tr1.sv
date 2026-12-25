primitive mux2(output y, input a, b, s); table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; endtable endprimitive
module sub1(input [3:0] i, output [3:0] o); assign o = i; endmodule
module t_tr1(input clk, input signed [7:0] a, input [2:0] b, input s, output signed [15:0] y, output [15:0] z); assign y = s ? a : b; assign z = s ? a : -8'sd1; endmodule //S a=255,b=7,s=1;s=0 //O y,z //W y 00ff (unsigned mix) 7 ; z ffff ffff
