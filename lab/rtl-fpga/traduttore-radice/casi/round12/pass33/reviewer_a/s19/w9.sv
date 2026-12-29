module t(input clk, input [3:0] a, output logic [3:0] y); always_ff @(posedge clk) y[1:0] <= a[1:0]; always_ff @(posedge clk) y[3:2] <= a[3:2] ^ y[1:0]; endmodule
