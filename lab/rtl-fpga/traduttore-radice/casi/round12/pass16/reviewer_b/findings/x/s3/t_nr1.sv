primitive mux2(output y, input a, b, s); table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; endtable endprimitive
module sub1(input [3:0] i, output [3:0] o); assign o = i; endmodule
module t_nr1(input [7:0] a, output [7:0] y, output z); assign y = -a / 2; assign z = !a == ~|a; endmodule //S a=2 //O y,z //W y: ctx 32b: (2^32-2)/2 = 7fffffff -> ff ; 1
