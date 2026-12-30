// divider restoring + sqrt, for a MUL/DIV unit; signed handling
module s5 #(W=16) (input clk, rst_n, start, sgn, input [W-1:0] a, b, output logic [W-1:0] q, r, output logic done, busy, output logic [W/2-1:0] root);
 logic [2*W:0] acc; logic [$clog2(W):0] n; logic nq, nr; logic [W-1:0] dv; logic [W:0] diff; assign diff = acc[2*W:W] - {1'b0, dv};
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin busy <= 0; done <= 0; n <= 0; end else begin done <= 0; if (start && !busy) begin busy <= 1; n <= W; nq <= sgn & (a[W-1] ^ b[W-1]) & |b; nr <= sgn & a[W-1]; acc <= {{W{1'b0}}, (sgn && a[W-1]) ? -a : a, 1'b0}; dv <= sgn && $signed(b) < 0 ? -b : b; end else if (busy) begin acc <= diff[W] ? {acc[2*W-1:0], 1'b0} : {diff[W-1:0], acc[W-1:0], 1'b1}; n <= n - 1; if (n == 1) begin busy <= 0; done <= 1; end end end
 assign q = nq ? -acc[W-1:0] : acc[W-1:0], r = nr ? -acc[2*W:W+1] : acc[2*W:W+1];
 always_comb begin automatic logic [W-1:0] x = a; automatic logic [W-1:0] res = 0; for (logic [W-1:0] bitv = 1 << (W-2); bitv != 0; bitv >>= 2) begin if (x >= res + bitv) begin x -= res + bitv; res = (res >> 1) + bitv; end else res >>= 1; end root = res[W/2-1:0]; end
endmodule
