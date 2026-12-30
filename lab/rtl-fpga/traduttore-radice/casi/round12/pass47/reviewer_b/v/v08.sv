// two always_ff on opposite edges, sync reset synchroniser, ddr output, async set and reset
module v08(input logic clk, arst_n, aset, input logic [3:0] d, output logic q, output logic [3:0] a, b, c, output logic rs);
  logic r1; always_ff @(posedge clk or negedge arst_n) if (!arst_n) {rs, r1} <= 0; else {rs, r1} <= {r1, 1'b1};
  always_ff @(posedge clk or negedge rs) if (!rs) a <= 0; else a <= d ^ b;
  always_ff @(negedge clk or negedge rs) if (!rs) b <= 4'h9; else b <= a + d;
  assign q = clk ? a[0] : b[0];
  always @(posedge clk or posedge aset or negedge rs) if (!rs) c <= 0; else if (aset) c <= 4'hF; else c <= c - b;
endmodule
