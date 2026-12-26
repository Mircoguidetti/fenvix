module t(input clk, input [2:0] i, input [7:0] d, output logic [7:0] y, z, x, u);
  logic [7:0] m [6]; always_ff @(posedge clk) m[i] <= d;
  always @(m[i]) y = d;
  always @(m[2]) z = d;
  wire [7:0] mm = m[i] ^ m[i]; always @(mm) x = d;
  logic [7:0] l; always_latch if (clk) l = d; wire [7:0] ll = l & 8'h0; always @(ll or i) u = d;
endmodule
