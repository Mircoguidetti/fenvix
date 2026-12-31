package p; typedef struct packed { logic s; logic [4:0] e; logic [9:0] m; } f_t;
  function automatic f_t add(f_t a, f_t b); f_t h, l; logic [14:0] x; logic [13:0] mh, ml; logic [4:0] d; int n; if (a[14:0] >= b[14:0]) begin h = a; l = b; end else begin h = b; l = a; end
    d = h.e - l.e; mh = {1'b0, |h.e, h.m, 2'b0}; ml = {1'b0, |l.e, l.m, 2'b0} >> d; x = h.s == l.s ? mh + ml : mh - ml; if (x == 0) return '0; if (x[13]) begin add.s = h.s; add.e = h.e + 1; add.m = x[12:3]; return add; end
    n = 0; for (int i = 12; i >= 0; i--) if (x[i]) begin n = 12 - i; break; end if (h.e <= n) return {h.s, 15'b0}; x = x << n; return {h.s, 5'(h.e - n), x[11:2]}; endfunction endpackage
module t import p::*; #(parameter N = 128, L = $clog2(N)) (input logic clk, input f_t [N-1:0] x, output f_t y);
  f_t s [L+1][N]; always_ff @(posedge clk) begin for (int i = 0; i < N; i++) s[0][i] <= x[i]; for (int l = 0; l < L; l++) for (int i = 0; i < (N >> (l+1)); i++) s[l+1][i] <= add(s[l][2*i], s[l][2*i+1]); end assign y = s[L][0];
endmodule
