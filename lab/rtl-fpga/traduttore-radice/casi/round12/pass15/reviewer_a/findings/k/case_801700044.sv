//C clk=2
module t(input clk, input [7:0] a, input [7:0] b, input [7:0] c, output [47:0] y);
logic [7:0] T[8]; initial for (int i=0;i<8;i++) T[i] = 8'(i*37+5);
task automatic f(input [7:0] x, input [7:0] y, input [2:0] n, output [7:0] r); logic [7:0] v, w; logic [7:0] m[4]; v = x; w = y; for (int q=0;q<4;q++) m[q] = x + 8'(q); if (n == 0) begin r = x ^ y; return; end if (n != 0) f((v ^ 8'd193), (n[0] ? T[3'(n)] : (y[n] ? m[n[1:0]] : m[2])), n - 3'd1, m[1]); g((T[3'(n)] + (m[n[1:0]] >> x[1:0])), (T[x[2:0]] + (m[n[1:0]] >> n)), n - 3'd1, m[1]); v = T[x[2:0]]; x = (y + (T[x[2:0]] - m[2])); r = v; endtask
task automatic g(input [7:0] x, input [7:0] y, input [2:0] n, output [7:0] r); logic [7:0] v, w; logic [7:0] m[4]; v = x; w = y; for (int q=0;q<4;q++) m[q] = x + 8'(q); if (n == 0) begin r = x ^ y; return; end for (int i0=0; i0<2; i0++) begin w[4 +: 4] = v; if (n[0]) break; if (x[i0]) break; if (T[x[2:0]] == 8'(n)) begin v = ((y >> n) - (n[0] ? m[n[1:0]] : 8'(i0))); end else begin v = m[2]; x = v[3]; end end f(x[n], ((x + y) & T[3'(n)]), n - 3'd1, w); for (int i0=0; i0<2; i0++) begin if (n[0]) begin y = (y[n] ? 8'(n) : (T[x[2:0]] & w)); end else begin w[y[1:0] +: 4] = (x[3] ? (w - v) : m[n[1:0]][0]); end for (int i1=0; i1<2; i1++) begin x = ((8'(n) + m[n[1:0]]) | T[3'(n)]); m[n[1:0]] = (w & w[x[2:0] +: 2]); if (x < y) continue; y = (x[i1] ? m[2][x[2:0] +: 2] : v[i0 +: 2]); end if (y[n]) break; if (n[0]) begin v[y[2:0]] = y; end end r = ((T[x[2:0]] | T[3'(n)]) + 8'(n)); endtask
logic [7:0] k, h, s; logic [7:0] ar[2];
always_comb begin f(a, s, 3'(c[1:0] % 3), k); k = k + 1; end
always @(posedge clk) begin f(a, b, 3'(c[1:0] % 3), h);  s <= h ^ k; f(s, a, 3'd1, ar[c[5]]); end
logic [7:0] l; always_latch if (!clk) begin f(a, b, 3'(c[1:0] % 3), l); end
assign y = {k, h, s, l, ar[0], ar[1]};
endmodule
