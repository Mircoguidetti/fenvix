module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [15:0] o);
 logic [15:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= s; end
 always_comb begin v[8 +: 8] = a; y1 = (s[1] ? u : s); if (b == 3) begin for (int i=0; i<8; i++) v[8+i] = s[i%4]; v[8 + p[2:0]] = ~b; v[8 + p[2:0]] = (a ^ p); v[8 +: 8] = (s[1] ? b : p); end else begin y1[2] = v[8 +: 8] ^ a[0]; if (b == 3) begin y1[0] = v[10 +: 6] ^ a[0]; v[8 +: 8] = (p[0] ? a : b); for (int i=0; i<8; i++) if (p[1:0] == i) v[8+i] = a[0]; end else begin y1[3:2] = ~a; v[10 +: 2] = ~a; y1[0] = v[8] ^ s[0]; v[8 + p[2:0]] = u; end v[10] = ~a; for (int i=0; i<8; i++) y1[i%4] = v[8 + ((i + p) % 8)]; end y1[2] = v[8 + p[2:0]] ^ s[0]; y1[0] = v[9 +: 6] ^ s[0]; end
 always_comb begin v[0 +: 8] = ~b; y0 = p; v[0 + p[2:0]] = (p + p); y0[3:2] = a; end
 assign o = v;
endmodule
