module t(input clk, input logic signed [3:0][2:0] a, input [1:0] n, input [7:0] d, input [1:0] r, output [7:0] y);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) m[$signed(a[n])] <= d;
  assign y = m[r];
endmodule
