module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= s; end
 always_latch if (clk) begin v[0 +: 4] = (p - a); y0 = 0; y0[0] = v[0 +: 2] ^ s[0]; v[2] = ~s; end
 always_comb begin v[4 +: 4] = (s + a); y1 = (p[0] ? p : p); v[6] = b; for (int i=0; i<4; i++) y1[i%4] = v[4 + ((i + p) % 4)]; if (a[1]) begin y1[3:2] = (b + p); y1[3] = v[4 + p[0] +: 2] ^ u[0]; for (int i=0; i<4; i++) y1[i%4] = v[4 + ((i + p) % 4)]; y1[3:2] = (p[0] ? b : b); end else begin if (b == 3) begin y1[3] = v[4 +: 2] ^ u[0]; y1[1] = v[4 +: 4] ^ a[0]; y1[2] = v[4 + p[1:0]] ^ s[0]; y1[2] = v[4 +: 4] ^ u[0]; end else begin y1[2] = v[4 +: 1] ^ s[0]; y1[3:2] = ~a; y1[3] = v[4 + p[1:0]] ^ s[0]; y1[1:0] = f(v[4 + p[1:0]]); end for (int i=0; i<4; i++) y1[i%4] = v[4 + ((i + p) % 4)]; end v[4] = (p[0] ? a : u); end
 assign o = v;
endmodule
