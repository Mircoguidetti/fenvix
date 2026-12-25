//C clk=2
module t(input clk, input [7:0] a, input [7:0] b, input [7:0] c, output [47:0] y);
logic [7:0] T[8]; initial for (int i=0;i<8;i++) T[i] = 8'(i*37+5);
task automatic f(input [7:0] x, input [7:0] y, input [2:0] n, output [7:0] r); logic [7:0] v, w; logic [7:0] m[4]; v = x; w = y; for (int q=0;q<4;q++) m[q] = x + 8'(q); if (n == 0) begin r = x ^ y; return; end if (x[4]) begin if (n[0]) begin y = 8'd85; end else begin m[x[1:0]][3:0] = (x[6] ? x : (n[0] ? 8'd134 : m[2])); w = T[3'(n)]; end if (x[0]) begin v[y[2:0]] = v; end else begin w[{n[0],2'b0} +: 4] = 8'(n); v[2] = ((x + T[3'(n)]) & (8'(n) - v)); end end m[x[1:0]][3:0] = ((v + m[n[1:0]]) & w[0]); g(x, m[2][x[2:0]], n - 3'd1, w); if (n[0]) begin m[x[1:0]][3:0] = T[3'(n)]; end else begin w[{n[0],2'b0} +: 4] = m[2]; end y = (x == x ? (y[n] ? y : 8'(n)) : 8'(n)); r = w; endtask
task automatic g(input [7:0] x, input [7:0] y, input [2:0] n, output [7:0] r); logic [7:0] v, w; logic [7:0] m[4]; v = x; w = y; for (int q=0;q<4;q++) m[q] = x + 8'(q); if (n == 0) begin r = x ^ y; return; end x = v; w = 8'(n); f(8'(n), (T[3'(n)] >> 1), n - 3'd1, v); for (int i0=0; i0<2; i0++) begin v = (T[3'(n)] + (T[x[2:0]] | m[2])); if (x[i0]) continue; if (n[0]) break; end r = (8'd14 + m[2][3 +: 2]); endtask
logic [7:0] k, h, s; logic [7:0] ar[2];
always_comb begin f(a, s, 3'(c[1:0] % 3), k); if (c[3]) f(k, b, 3'd1, k); end
always @(posedge clk) begin f(h, b, 3'(c[1:0] % 3), h); if (c[4]) s <= h ^ k;  end
logic [7:0] l; always_latch if (!clk) begin f(a, b, 3'(c[1:0] % 3), l); end
assign y = {k, h, s, l, ar[0], ar[1]};
endmodule
