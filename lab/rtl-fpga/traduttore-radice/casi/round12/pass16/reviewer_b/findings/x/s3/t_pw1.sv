primitive mux2(output y, input a, b, s); table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; endtable endprimitive
module sub1(input [3:0] i, output [3:0] o); assign o = i; endmodule
module t_pw1(input signed [3:0] a, input signed [2:0] b, output signed [7:0] y); assign y = a ** b; endmodule //S a=2,b=7;a=15,b=5;a=1,b=6;a=13,b=3;a=15,b=6 //O y //W 0 ff(-1**-3) 1 e5(-27) 1
