module t_s1(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] m [2]; always_comb begin o = m[0]; m[0] = a; m[1] = a + 1; end endmodule
module t_s2(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] m [4]; always_comb begin o = m[a[1:0]]; for (int i = 0; i < 4; i++) m[i] = a + i; end endmodule
module t_s3(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] m [2]; always_comb begin m[0] = m[1]; m[1] = a; o = m[0]; end endmodule
