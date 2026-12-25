module t_w2(input clk, input [7:0] a, output logic [7:0] o); logic [1:0] v; always_comb begin v[0] = v[1]; v[1] = a[0]; o = v; end endmodule
