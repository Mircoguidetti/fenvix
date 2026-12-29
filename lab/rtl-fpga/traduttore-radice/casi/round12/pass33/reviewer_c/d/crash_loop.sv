typedef logic signed [2:0] idx;
module t(input clk, input idx [3:0] a, input [3:0] en, input [7:0] d, input [1:0] r, output [7:0] y);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) for (int k = 0; k < 4; k++) if (en[k]) m[a[k]] <= d + 8'(k);
  assign y = m[r];
endmodule
