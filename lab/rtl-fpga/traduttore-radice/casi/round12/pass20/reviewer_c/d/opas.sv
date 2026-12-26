module t_opas(input clk, input [7:0] a, output logic [31:0] o); logic [3:0][7:0] m; always_comb begin int i; i = 0; m = {4{a}}; m[i++] += 8'd3; m[i++] <<= 1; m[i] ^= {i[7:0]}; o = m; end endmodule
