`define SZ 3
// FP16 adder tree of N lanes with a function add, generate by levels in a triangular packed array, all in the function style
module t07 #(parameter int N = `ifdef SZ `SZ `else 8 `endif) (input logic clk, input logic [N-1:0][15:0] x, output logic [15:0] y);
  function automatic logic [15:0] add(input logic [15:0] a, b);
    logic [15:0] l, s; logic [4:0] d; logic [14:0] ml, ms; logic [15:0] m; logic signed [6:0] e; int z; logic [10:0] r;
    if (a[14:0] >= b[14:0]) begin l = a; s = b; end else begin l = b; s = a; end
    d = l[14:10] - s[14:10]; ml = {|l[14:10], l[9:0], 4'b0}; ms = {|s[14:10], s[9:0], 4'b0} >> d; m = l[15] == s[15] ? {1'b0, ml} + {1'b0, ms} : {1'b0, ml} - {1'b0, ms}; e = {2'b0, l[14:10]};
    if (m[15]) begin m >>= 1; e++; end else begin z = 0; for (int i = 14; i >= 0; i--) if (m[i]) break; else z++; if (z >= e) z = e > 0 ? e - 1 : 0; m <<= z; e -= 7'(z); end
    r = {1'b0, m[13:4]} + 11'(m[3] & (m[4] | (|m[2:0]))); if (r[10]) e++; if (!m[14]) e = 0; return m == 0 ? '0 : e >= 31 ? {l[15], 5'h1f, 10'b0} : {l[15], e[4:0], r[9:0]};
  endfunction
  localparam int L = $clog2(N); logic [L:0][N-1:0][15:0] t; assign t[0] = x;
  for (genvar l = 0; l < L; l++) begin : g for (genvar i = 0; i < (N >> (l + 1)); i++) begin : h always_ff @(posedge clk) t[l+1][i] <= add(t[l][2*i], t[l][2*i+1]); end end
  assign y = t[L][0];
endmodule
