module start_past(input clk, input [3:0] d, output reg [7:0] y, output reg [7:0] z, output reg [7:0] w); integer k, j; reg [7:0] v; reg [7:0] t [3];
  initial k = 3; initial begin j = 9; v = 8'ha5; t[0] = 1; t[1] = 2; t[2] = 3; end
  initial y = 100 / k; initial z = {7'd0, v[j]} + t[j]; initial w = 77 % (k - 3 + 5);
  always @(posedge clk) begin y <= y + d; z <= z ^ d; w <= w + d; end
endmodule
