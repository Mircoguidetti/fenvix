module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= b; end
 always_comb begin v[0 +: 6] = s; y0 = ~s; if (s[0]) begin v[0 +: 2] = (s[1] ? p : a); v[3] = s; end else begin y0[0] = v[0 + p[0] +: 2] ^ u[0]; for (int i=0; i<6; i++) if (p[1:0] == i) v[0+i] = a[0]; y0[3] = v[0 + p[1:0]] ^ u[0]; y0[1:0] = f(v[1 +: 4]); end y0[3:2] = (a & u); y0[1:0] = f(v[0 + p[1:0]]); if (u[1]) begin v[0 +: 6] = (b | a); if (a[1]) begin for (int i=0; i<6; i++) y0[i%4] = v[0 + ((i + p) % 6)]; y0[1] = v[0 +: 6] ^ u[0]; for (int i=0; i<6; i++) v[0+i] = s[i%4]; end else begin y0[1] = v[0 + p[1:0]] ^ u[0]; for (int i=0; i<6; i++) if (p[1:0] == i) v[0+i] = a[0]; end y0[2] = v[0 +: 6] ^ u[0]; for (int i=0; i<6; i++) if (p[1:0] == i) v[0+i] = a[0]; end end
 always_ff @(posedge clk) begin v[6 + p[1:0]] <= (s & u); y1 <= y1 ^ a; v[6 + p[1:0]] <= (p - u); end
 assign o = {v[5:0], v[11:6]};
endmodule
