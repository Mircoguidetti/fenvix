// the carry of a 64-bit adder, kept in the 65th bit, and mixed with a flag
module t(input clk, input [63:0] x, y, input f, output logic q);
  logic [64:0] a, b; logic c;
  wire o = 1'((a + b) >> 64) ^ c;
  always_ff @(posedge clk) begin a <= {1'b0, x}; b <= {1'b1, y}; c <= f; q <= ((a[64] ^ b[64]) ^ c) == o; end
endmodule
