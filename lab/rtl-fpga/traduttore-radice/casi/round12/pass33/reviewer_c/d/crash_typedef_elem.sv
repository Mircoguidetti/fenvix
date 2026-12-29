typedef logic signed [2:0] idx;
module t(input clk, input idx [3:0] a, input [1:0] n, input [7:0] d, input [1:0] r, output [7:0] y);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) m[a[n]] <= d;
  assign y = m[r];
endmodule
