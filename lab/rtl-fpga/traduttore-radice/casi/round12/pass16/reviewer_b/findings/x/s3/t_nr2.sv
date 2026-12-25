primitive mux2(output y, input a, b, s); table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; endtable endprimitive
module sub1(input [3:0] i, output [3:0] o); assign o = i; endmodule
module t_nr2(input [7:0] a, output [31:0] y); assign y = -a / 2; endmodule //S a=2 //O y //W 7fffffff
