module t(input clk, input [63:0] x, y, input f, output logic q, r);
  logic [64:0] a, b, s; logic c;
  assign s = a - b;
  always_ff @(posedge clk) begin a <= {1'b0, x}; b <= {1'b0, y}; c <= f; q <= s[64] ^ c; r <= (s[64] ^ c) == (a < b); end
endmodule
