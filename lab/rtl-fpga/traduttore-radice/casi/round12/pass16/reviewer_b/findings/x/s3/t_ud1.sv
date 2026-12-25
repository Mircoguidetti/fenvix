primitive mux2(output y, input a, b, s); table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; endtable endprimitive
module sub1(input [3:0] i, output [3:0] o); assign o = i; endmodule
module t_ud1(input a, b, s, output y); mux2 m(y, a, b, s); endmodule //S a=1,b=0,s=0;s=1;b=1;a=0;s=0 //O y //W 1 0 1 1 0
