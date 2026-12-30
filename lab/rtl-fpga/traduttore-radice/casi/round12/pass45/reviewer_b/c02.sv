module c02 #(parameter type T = logic signed [7:0], parameter int N = 5)(input clk, input T a [N], input T b [N], input [2:0] s, output logic signed [31:0] y, output T m, output logic [N-1:0] oh); typedef struct packed {logic v; T x; logic [$clog2(N)-1:0] i;} w_t; w_t t [2*N-1];
 function automatic w_t best(w_t p, w_t q); return !q.v ? p : !p.v ? q : T'(p.x) >= T'(q.x) ? p : q; endfunction
 always_comb begin for (int i = 0; i < N; i++) t[N-1+i] = '{v: i != s, x: a[i], i: i}; for (int i = N-2; i >= 0; i--) t[i] = best(t[2*i+1], t[2*i+2]); m = t[0].x; oh = '0; oh[t[0].i] = t[0].v; end
 always_ff @(posedge clk) begin automatic logic signed [31:0] z = 0; foreach (a[i]) z += a[i] * b[i]; y <= z; end endmodule
