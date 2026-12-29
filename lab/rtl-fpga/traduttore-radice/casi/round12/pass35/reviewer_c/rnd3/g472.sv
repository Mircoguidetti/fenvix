module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= p ^ K; end
 always_latch if (!clk) begin v[4 +: 4] = ~b; y1 = 0; if (a[1]) begin y1[3] = v[4 +: 4] ^ a[0]; v[4 + p[1:0]] = (s[1] ? b : b); y1[2] = v[4 + p[0] +: 2] ^ u[0]; end else begin for (int i=0; i<4; i++) if (p[1:0] == i) v[4+i] = a[0]; v[4 + p[0] +: 2] = (a[0] ? a : b); v[4] = (b + a); y1[3:2] = s; end v[4 + p[0] +: 2] = b; if (b == 3) begin v[4 + p[1:0]] = b; y1[3] = v[4 +: 4] ^ u[0]; end else begin y1[3:2] = (u < 3 ? b : a); for (int i=0; i<4; i++) v[4+i] = a[i%4]; v[4 + p[1:0]] = ~u; y1[3:2] = a; end end
 always_latch if (a[0]) begin v[0 +: 4] = s; y0 = 0; v[0 + p[1:0]] = (b & s); for (int i=0; i<4; i++) y0[i%4] = v[0 + ((i + p) % 4)]; v[0 +: 4] = p; end
 assign o = v;
endmodule
