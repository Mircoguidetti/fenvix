module v2(input wclk, input rclk, input rst_n, input push, input pop, input [7:0] d, output logic [7:0] q, output full, output empty);
  logic [7:0] m [8]; logic [3:0] wb, wg, rb, rg, w1, w2, r1, r2; wire [3:0] wn = wb + (push & ~full), rn = rb + (pop & ~empty);
  assign full = wg == {~r2[3:2], r2[1:0]}, empty = rg == w2;
  always_ff @(posedge wclk or negedge rst_n) if (!rst_n) {wb, wg, r1, r2} <= 0; else begin wb <= wn; wg <= wn ^ (wn >> 1); {r2, r1} <= {r1, rg}; if (push & ~full) m[wb[2:0]] <= d; end
  always_ff @(posedge rclk or negedge rst_n) if (!rst_n) {rb, rg, w1, w2} <= 0; else begin rb <= rn; rg <= rn ^ (rn >> 1); {w2, w1} <= {w1, wg}; q <= m[rn[2:0]]; end
endmodule
