module t(input [3:0] clk, input [3:0] d, output logic [3:0] q); for (genvar i=0;i<4;i++) always_ff @(posedge clk[i]) q[i] <= d[i]; endmodule
