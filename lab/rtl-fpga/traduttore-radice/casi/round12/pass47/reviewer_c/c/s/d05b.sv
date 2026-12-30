// 128 lane sorter/top-k bitonic, arrays of struct, function compare
package so; typedef struct packed {logic signed [15:0] k; logic [6:0] id;} it_t; function automatic logic gt(it_t a, b); return a.k > b.k || (a.k == b.k && a.id < b.id); endfunction endpackage
module d05b import so::*; #(parameter int N = 128) (input logic clk, iv, input logic signed [N-1:0][15:0] x, output it_t o [N], output logic ov);
  it_t w [N];
  always_comb begin it_t t; for (int i = 0; i < N; i++) w[i] = '{k: x[i], id: 7'(i)};
    for (int p = 2; p <= N; p <<= 1) begin for (int i = 0; i < N; i++) if ((i & (p-1)) < p/2) begin int j; j = i ^ (p-1); if (gt(w[j], w[i])) begin t = w[i]; w[i] = w[j]; w[j] = t; end end
      for (int q = p / 2; q >= 2; q >>= 1) for (int i = 0; i < N; i++) if ((i & (q/2)) == 0) begin int j; j = i + q/2; if (gt(w[j], w[i])) begin t = w[i]; w[i] = w[j]; w[j] = t; end end end end
  always_ff @(posedge clk) begin ov <= iv; if (iv) o <= w; end
endmodule
