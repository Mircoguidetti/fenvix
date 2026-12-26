module n1(input clk, input [2:0] a, output logic [15:0][3:0] c); always_ff @(posedge clk) for (int i = 0; i < 16; i++) c[i] <= c[i] + a; endmodule
