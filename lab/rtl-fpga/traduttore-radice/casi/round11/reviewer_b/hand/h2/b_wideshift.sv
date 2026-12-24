//C clk=2
module b_wideshift(input clk, input rst, input [15:0] d, input [6:0] n, output reg [127:0] q, output [127:0] l, output [127:0] r, output signed [127:0] ra, output [15:0] x); always @(posedge clk) if (rst) q <= 0; else q <= {q[111:0], d}; assign l = q << n; assign r = q >> n; assign ra = $signed(q) >>> n; assign x = q[n[6:4] * 16 +: 16]; endmodule
