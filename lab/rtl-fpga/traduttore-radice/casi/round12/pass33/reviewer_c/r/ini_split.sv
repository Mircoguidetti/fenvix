module t(input clk, input [7:0] d, output reg [7:0] q, output [3:0] z);
  reg [7:0] w; initial w = 8'h35; assign z = w[3:0]; genvar i; generate for (i = 0; i < 8; i = i + 1) begin : g always @(posedge clk) w[i] <= d[i] ^ w[7-i]; end endgenerate always @(posedge clk) q <= w;
endmodule
