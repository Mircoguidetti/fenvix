module t(input logic [1:0] clk, input logic [7:0] d, output logic [1:0][7:0] q); for (genvar i=0;i<2;i++) always_ff @(posedge clk[i]) q[i] <= d + i; endmodule
