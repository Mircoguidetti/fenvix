module t(input clk, rst, en, input [4095:0] d, e, output logic [4095:0] q); always_ff @(posedge clk) for (int i = 4095; i >= 0; i--) if (rst) q[i] <= 0; else if (e[i]) q[i] <= d[i]; endmodule
