module t #(parameter W = 16)(input clk, rst, start, sg, input [W-1:0] a, b, output logic busy, done, output logic [W-1:0] q, r);
  logic [W-1:0] dv, quo; logic [W:0] rem; logic [$clog2(W+1)-1:0] n; logic nq, nr; wire [W:0] sub = {rem[W-1:0], quo[W-1]} - {1'b0, dv};
  always_ff @(posedge clk) if (rst) begin busy <= 0; done <= 0; end else begin done <= 0;
    if (!busy && start) begin busy <= 1; n <= W; rem <= 0; nq <= sg & (a[W-1] ^ b[W-1]) & (b != 0); nr <= sg & a[W-1]; quo <= sg && a[W-1] ? -a : a; dv <= sg && $signed(b) < 0 ? -b : b; end
    else if (busy) if (n == 0) begin busy <= 0; done <= 1; q <= nq ? -quo : quo; r <= nr ? -rem[W-1:0] : rem[W-1:0]; end
      else begin n <= n - 1; quo <= {quo[W-2:0], ~sub[W]}; rem <= sub[W] ? {rem[W-1:0], quo[W-1]} : sub; end end
endmodule
