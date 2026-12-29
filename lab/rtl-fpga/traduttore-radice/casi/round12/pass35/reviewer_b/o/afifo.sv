module afifo(input logic wclk, rclk, wrst_n, rrst_n, push, pop, input logic [7:0] d, output logic [7:0] q, output logic full, empty);
  logic [7:0] m [0:15]; logic [4:0] wb, wg, rb, rg; logic [4:0] w1, w2, r1, r2;
  function automatic [4:0] gray(input [4:0] b); gray = b ^ (b >> 1); endfunction
  wire [4:0] wbn = wb + 5'(push & ~full), rbn = rb + 5'(pop & ~empty);
  always_ff @(posedge wclk) if (push & ~full) m[wb[3:0]] <= d;
  assign q = m[rb[3:0]];
  always_ff @(posedge wclk or negedge wrst_n) if (!wrst_n) {wb, wg, r1, r2, full} <= '0; else begin wb <= wbn; wg <= gray(wbn); {r2, r1} <= {r1, rg}; full <= gray(wbn) == {~r2[4:3], r2[2:0]}; end
  always_ff @(posedge rclk or negedge rrst_n) if (!rrst_n) begin {rb, rg, w1, w2} <= '0; empty <= 1; end else begin rb <= rbn; rg <= gray(rbn); {w2, w1} <= {w1, wg}; empty <= gray(rbn) == w2; end
endmodule
