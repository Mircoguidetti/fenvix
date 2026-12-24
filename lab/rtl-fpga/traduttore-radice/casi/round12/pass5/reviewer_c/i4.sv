module i4(input clk, input en, input [7:0] d, output logic [7:0] q, output logic [7:0] s);
  typedef struct packed { logic [3:0] hi; logic [3:0] lo; } p_t;
  p_t n, r;
  always_comb begin n = r; if (en) begin n.lo = n.hi + d[3:0]; n.hi = n.lo ^ d[7:4]; end end
  always_ff @(posedge clk) r <= n;
  assign q = r; assign s = n;
endmodule
