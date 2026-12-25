module t_minmax(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] m[4]; always_comb begin foreach (m[i]) m[i] = a >> i; y = m.sum(); end endmodule
