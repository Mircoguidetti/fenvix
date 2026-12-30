// iterative divider + sqrt, function with while loops, signed %, /, enum in case inside, wildcard
module e05 #(parameter int W = 24) (input logic clk, rst_n, st, input logic [1:0] op, input logic signed [W-1:0] a, b, output logic signed [W-1:0] y, output logic bz, output logic signed [W-1:0] ref_q, ref_r);
  typedef enum {I, R, F} s_t; s_t s; logic [W-1:0] q, d; logic [W:0] r; logic [5:0] n; logic nq, nr, z; logic [1:0] o;
  function automatic logic [W-1:0] ab(input logic signed [W-1:0] v); return v[W-1] ? W'(-v) : v; endfunction
  wire [W:0] sh = {r[W-1:0], q[W-1]}; wire [W+1:0] df = {1'b0, sh} - {2'b0, d};
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin s <= I; y <= '0; {q, d, r, n, nq, nr, z, o} <= '0; end else case (s) I: if (st) begin q <= ab(a); d <= ab(b); r <= 0; n <= W - 1; nq <= a[W-1] ^ b[W-1]; nr <= a[W-1]; z <= b == 0; o <= op; s <= R; end
    R: begin q <= {q[W-2:0], !df[W+1]}; r <= df[W+1] ? sh : df[W:0]; n <= n - 1; if (n == 0) s <= F; end F: begin y <= z ? '1 : o[0] ? (nr ? -r[W-1:0] : r[W-1:0]) : nq ? -q : q; s <= I; end endcase
  assign bz = s != I; assign ref_q = b == 0 ? '1 : a / b; assign ref_r = b == 0 ? a : a % b;
endmodule
