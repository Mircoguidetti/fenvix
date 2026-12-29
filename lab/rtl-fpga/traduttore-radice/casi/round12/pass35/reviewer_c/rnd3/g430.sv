module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= p ^ K; end
 always_comb begin v[6 +: 6] = u; y1 = (a - a); if (u[1]) begin v[6 + p[0] +: 2] = u; y1[1:0] = f(v[6 + p[1:0]]); if (a[1]) begin y1[3:2] = ~b; v[7] = b; for (int i=0; i<6; i++) if (p[1:0] == i) v[6+i] = a[0]; y1[3:2] = (a & p); end else begin v[6 + p[0] +: 2] = (a[0] ? a : b); y1[3:2] = (a[0] ? a : a); y1[1:0] = f(v[6 +: 6]); y1[0] = v[6 +: 6] ^ a[0]; end if (b == 3) begin y1[0] = v[6] ^ a[0]; y1[1:0] = f(v[6 + p[0] +: 2]); v[6 +: 6] = (u | b); end else begin v[6 +: 6] = ~a; v[6 + p[1:0]] = b; for (int i=0; i<6; i++) if (p[1:0] == i) v[6+i] = a[0]; for (int i=0; i<6; i++) if (p[1:0] == i) v[6+i] = a[0]; end end v[6 + p[1:0]] = ~p; v[6 + p[1:0]] = (u < 3 ? a : a); end
 always_comb begin v[0 +: 6] = ~s; y0 = ~b; v[0 +: 5] = (a[0] ? u : s); for (int i=0; i<6; i++) y0[i%4] = v[0 + ((i + p) % 6)]; v[0 + p[1:0]] = (u < 3 ? b : a); end
 assign o = {v[5:0], v[11:6]};
endmodule
