primitive mux2(output y, input a, b, s); table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; endtable endprimitive
module sub1(input [3:0] i, output [3:0] o); assign o = i; endmodule
module t_ca1(input signed [2:0] a, output [7:0] y, z, output signed [7:0] w); assign y = 5'(a); assign z = 8'(a); assign w = signed'({1'b1, a}); endmodule //S a=4 //O y,z,w //W 5'(-4)=11100 signed cast keeps sign: fc ; fc ; {1100}=-4 fc
