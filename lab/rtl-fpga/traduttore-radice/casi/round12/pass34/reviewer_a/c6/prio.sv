module t(input clk, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk) priority if (d[0]) q <= 1; else if (d[1]) q <= 2; endmodule
