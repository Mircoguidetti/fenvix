module t(input clk, input [64:0] a, b, input neg, output logic [64:0] y, output logic z);
  logic [64:0] p, q; logic n;
  wire [64:0] d = p - q;
  always_ff @(posedge clk) begin p <= a; q <= b; n <= neg; y <= (d[64] ^ n) ? -d : d; z <= (d[64] ^ n) != 0; end
endmodule
