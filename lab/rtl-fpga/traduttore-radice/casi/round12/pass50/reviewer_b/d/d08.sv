// sequential divider and square root, signed option
module d08 #(parameter W=12)(input clk, rst, start, sg, input [W-1:0] a, b, output reg [W-1:0] q, r, output reg done, output [W/2-1:0] sq);
  reg [W:0] p; reg [W-1:0] x, y; reg [$clog2(W+1)-1:0] n; reg run, nq, nr; wire [W:0] t = {p[W-1:0], x[W-1]} - {1'b0, y};
  always @(posedge clk) if (rst) begin run <= 0; done <= 0; end else begin done <= 0; if (start & ~run) begin run <= 1; n <= W; p <= 0; x <= sg && a[W-1] ? -a : a; y <= sg && b[W-1] ? -b : b; nq <= sg & (a[W-1] ^ b[W-1]) & |b; nr <= sg & a[W-1]; end
    else if (run) begin if (n != 0) begin p <= t[W] ? {p[W-1:0], x[W-1]} : t; x <= {x[W-2:0], ~t[W]}; n <= n - 1; end else begin run <= 0; done <= 1; q <= nq ? -x : x; r <= nr ? -p[W-1:0] : p[W-1:0]; end end end
  function [W/2-1:0] isq(input [W-1:0] v); reg [W/2-1:0] s; integer i; begin s = 0; for (i = W/2-1; i >= 0; i = i - 1) begin s[i] = 1'b1; if (s * s > v) s[i] = 1'b0; end isq = s; end endfunction
  assign sq = isq(a);
endmodule
