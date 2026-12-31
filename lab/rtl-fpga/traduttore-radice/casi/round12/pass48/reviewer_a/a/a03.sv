//C wclk=2,rclk=6
module sync #(W=4)(input logic clk, rst_n, input logic [W-1:0] d, output logic [W-1:0] q); logic [W-1:0] m; always_ff @(posedge clk or negedge rst_n) if (!rst_n) {q, m} <= '0; else {q, m} <= {m, d}; endmodule
module t #(D=8, W=16, L=$clog2(D))(input logic wclk, rclk, rst_n, input logic push, pop, input logic [W-1:0] d, output logic [W-1:0] q, output logic full, empty, afull);
  logic [W-1:0] mem [D]; logic [L:0] wb, wg, rb, rg, wgs, rgs; logic [L:0] wbn, wgn, rbn, rgn;
  assign wbn = wb + (L+1)'(push & ~full), wgn = wbn ^ (wbn >> 1), rbn = rb + (L+1)'(pop & ~empty), rgn = rbn ^ (rbn >> 1);
  sync #(L+1) s0(wclk, rst_n, rg, rgs), s1(rclk, rst_n, wg, wgs);
  function automatic logic [L:0] g2b(logic [L:0] g); g2b[L] = g[L]; for (int i = L - 1; i >= 0; i--) g2b[i] = g2b[i+1] ^ g[i]; endfunction
  always_ff @(posedge wclk or negedge rst_n) if (!rst_n) begin wb <= 0; wg <= 0; full <= 0; afull <= 0; end else begin wb <= wbn; wg <= wgn; full <= wgn == {~rgs[L:L-1], rgs[L-2:0]}; afull <= wbn - g2b(rgs) >= D - 2; end
  always_ff @(posedge rclk or negedge rst_n) if (!rst_n) begin rb <= 0; rg <= 0; empty <= 1; end else begin rb <= rbn; rg <= rgn; empty <= rgn == wgs; end
  always_ff @(posedge wclk) if (push && !full) mem[wb[L-1:0]] <= d;
  always_ff @(posedge rclk) if (pop && !empty) q <= mem[rb[L-1:0]];
endmodule
