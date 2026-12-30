// divided clock, clock gate by latch, gray fifo across domains
module v02_cg(input logic clk, en, output wire g); logic q; always_latch if (!clk) q = en; assign g = clk & q; endmodule
module v02(input logic clk, clk2, rst_n, input logic we, re, en, input logic [11:0] d, output logic [11:0] q, output logic full, empty, output logic [7:0] cnt);
  localparam A = 3; logic [11:0] m [1<<A]; logic [A:0] wb, wg, rb, rg, wq1, wq2, rq1, rq2; wire g;
  v02_cg u(.clk, .en, .g);
  function automatic logic [A:0] gray(logic [A:0] b); return b ^ (b >> 1); endfunction
  wire w = we & ~full, r = re & ~empty; wire [A:0] wn = wb + w, rn = rb + r;
  always_ff @(posedge clk, negedge rst_n) if (!rst_n) {wb, wg, rq1, rq2, full} <= '0; else begin {wb, wg} <= {wn, gray(wn)}; {rq2, rq1} <= {rq1, rg}; full <= gray(wn) == {~rq2[A:A-1], rq2[A-2:0]}; end
  always_ff @(posedge clk) if (w) m[wb[A-1:0]] <= d;
  always_ff @(posedge clk2, negedge rst_n) if (!rst_n) begin {rb, rg, wq1, wq2} <= '0; empty <= 1; end else begin {rb, rg} <= {rn, gray(rn)}; {wq2, wq1} <= {wq1, wg}; empty <= gray(rn) == wq2; end
  assign q = m[rb[A-1:0]];
  always_ff @(posedge g or negedge rst_n) if (!rst_n) cnt <= '0; else cnt <= cnt + 8'd3;
endmodule
