module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= b; end
 always_latch if (a[0]) begin v[4 +: 4] = b; y1 = 0; if (s[0]) begin y1[0] = v[4 + p[0] +: 2] ^ u[0]; v[4 + p[1:0]] = (s[1] ? b : p); if (s[0]) begin y1[0] = v[6] ^ a[0]; v[4] = ~p; end else begin y1[3] = v[4 +: 3] ^ u[0]; y1[3:2] = (p[0] ? u : b); end end for (int i=0; i<4; i++) if (p[1:0] == i) v[4+i] = a[0]; v[4 +: 1] = ~p; v[4 +: 1] = (b ^ s); end
 always_latch if (clk) begin v[0 +: 4] = (s[1] ? s : s); y0 = 0; y0[3:2] = b; y0[1:0] = f(v[0 +: 4]); v[0 +: 3] = a; y0[3:2] = (p[0] ? a : a); end
 assign o = {v[3:0], v[7:4]};
endmodule
