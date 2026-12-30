module l8 (input logic clk, input logic [1:0] a, output logic [1:0] y);
  let two(x) = 2'(x) * 2'd2; logic [1:0] x;
  assign x = a + 1; assign y = two(a) ^ x;
  logic q; always_ff @(posedge clk) q <= y[0];
endmodule
