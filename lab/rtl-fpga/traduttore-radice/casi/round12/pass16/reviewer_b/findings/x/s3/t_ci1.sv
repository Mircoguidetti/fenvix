primitive mux2(output y, input a, b, s); table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; endtable endprimitive
module sub1(input [3:0] i, output [3:0] o); assign o = i; endmodule
module t_ci1(input [7:0] a, output logic [1:0] y); always_comb case (a) inside [1:5]: y = 1; 8'b1???_0000: y = 2; default: y = 3; endcase endmodule //S a=0;a=3;a=144;a=200 //O y //W 3 1 2 3
