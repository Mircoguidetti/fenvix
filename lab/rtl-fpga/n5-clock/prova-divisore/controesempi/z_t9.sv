module q(input clk, input [3:0] x, output [3:0] o0, output [3:0] o1);
  logic [3:0] r1, r2;
  always_ff @(negedge clk) r1 <= x;
  always_ff @(negedge clk) r2 <= r1 + x;
  assign o0 = r1; assign o1 = r2;
endmodule
