// 65-128 bit: carry of last word used in several ways
module f02(input clk, input [66:0] a, b, input [6:0] k, output [66:0] x, y, output c, d, e, output [31:0] h, output reg [66:0] r, output [67:0] w, output z);
  wire [66:0] t = a + b, u = a - b, v = ~a, n = -b; assign x = (t ^ u) >> k; assign y = c ? t : (v | n); assign c = t < a; assign d = (t >> 64) == 3'd5; assign e = t == u;
  assign h = (a * b) >> 40; assign w = {1'b0, u} + {1'b0, t}; assign z = ^t ^ (&(u | t)) ^ (|n[66:60]);
  always @(posedge clk) begin r <= {t[65:0], u[66]} ^ (v >> k[4:0]); if (k[6]) r[66 -: 5] <= t[66 -: 5] + u[4:0]; end
endmodule
