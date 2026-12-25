module dw_bits_loop(input clk, input [79:0] x, input [3:0] k, output logic [79:0] y); always_ff @(posedge clk) for (int i = 0; i < 80; i++) if (x[i]) y[(i + k) % 80] <= ~x[(i + 1) % 80]; endmodule
