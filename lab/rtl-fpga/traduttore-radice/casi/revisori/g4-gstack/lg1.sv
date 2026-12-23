module t(input clk, input rst_n, input a, input [3:0] x, output logic [3:0] q);
  logic ck; assign ck = clk;
  logic r; assign r = rst_n;
  always_ff @(posedge ck or negedge r) if (!r) q <= 4'd5; else if (a) q <= x;
endmodule
