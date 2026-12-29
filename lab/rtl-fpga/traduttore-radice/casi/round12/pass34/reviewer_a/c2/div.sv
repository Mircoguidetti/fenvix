module t #(parameter W=12)(input clk, rst, start, sgn, input [W-1:0] n, d, output logic [W-1:0] q, r, output logic busy, done, dz);
 logic [W:0] acc, an; logic [W-1:0] qq, dd; logic [$clog2(W):0] c; logic nq, nr; wire [W:0] sub = {acc[W-1:0], qq[W-1]} - {1'b0, dd};
 always_ff @(posedge clk) begin done <= 0; if (rst) busy <= 0; else if (!busy) begin if (start) begin dz <= d == 0; busy <= 1; c <= W; acc <= 0; qq <= sgn && n[W-1] ? -n : n; dd <= sgn & d[W-1] ? -d : d; nq <= sgn & (n[W-1] ^ d[W-1]); nr <= sgn & n[W-1]; end end
  else if (c != 0) begin c <= c - 1; if (!sub[W]) begin acc <= sub; qq <= {qq[W-2:0], 1'b1}; end else begin acc <= {acc[W-1:0], qq[W-1]}; qq <= qq << 1; end end
  else begin busy <= 0; done <= 1; q <= nq ? -qq : qq; r <= nr ? -acc[W-1:0] : acc[W-1:0]; end end
endmodule
