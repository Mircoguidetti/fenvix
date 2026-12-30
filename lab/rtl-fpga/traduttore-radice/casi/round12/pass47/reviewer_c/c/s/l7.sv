interface i7 (input logic clk); logic [1:0] d; endinterface
module l7 (input logic clk, input logic [1:0] a, output logic [1:0] y);
  let two(x) = 2'(x) * 2'd2;
  i7 x (.clk);
  assign x.d = a; assign y = two(a);
  logic q; always_ff @(posedge clk) q <= y[0] ^ x.d[1];
endmodule
