module t_bc(input clk, input [7:0] a, output logic [7:0] o); logic m [2] = '{1, 1}; always_comb begin m[0] = a[0]; m[1] = a[1]; end assign o = m[a[2]]; endmodule
