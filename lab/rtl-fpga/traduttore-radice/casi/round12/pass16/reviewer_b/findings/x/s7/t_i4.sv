module drv(input [3:0] a, output [3:0] o); assign o = a + 1; endmodule
module t_i4(input [2:0] i, input [3:0] d, output logic [3:0] y); logic [3:0] m [4]; task automatic g(input [3:0] v, output [3:0] o); o = v; endtask always_comb begin m = '{default: 0}; g(d, m[i]); y = m[1]; end endmodule //S i=5,d=7 //O y //W 0
