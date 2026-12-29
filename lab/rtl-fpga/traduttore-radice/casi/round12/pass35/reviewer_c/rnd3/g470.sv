module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= s; end
 always_comb begin v[4 +: 4] = (s[1] ? b : b); y1 = ~p; if (p[0]) begin v[4 +: 3] = b; if (b == 3) begin y1[0] = v[4 +: 4] ^ s[0]; v[6 +: 1] = s; for (int i=0; i<4; i++) v[4+i] = b[i%4]; end else begin y1[3:2] = (u < 3 ? a : u); v[4 +: 2] = ~s; for (int i=0; i<4; i++) if (p[1:0] == i) v[4+i] = a[0]; y1[1:0] = f(v[4 + p[1:0]]); end end else begin y1[1] = v[4 +: 2] ^ s[0]; if (b == 3) begin for (int i=0; i<4; i++) if (p[1:0] == i) v[4+i] = a[0]; y1[2] = v[4 + p[1:0]] ^ s[0]; for (int i=0; i<4; i++) v[4+i] = b[i%4]; y1[3:2] = (p[0] ? b : s); end if (u[1]) begin v[7 +: 1] = ~p; v[5 +: 2] = ~u; end else begin v[7] = (s[1] ? a : s); v[4 + p[0] +: 2] = (b & b); for (int i=0; i<4; i++) if (p[1:0] == i) v[4+i] = a[0]; v[4 + p[1:0]] = a; end end y1[3] = v[4 + p[0] +: 2] ^ u[0]; for (int i=0; i<4; i++) v[4+i] = b[i%4]; y1[0] = v[4 +: 4] ^ u[0]; end
 always_comb begin v[0 +: 4] = (u < 3 ? a : p); y0 = a; v[0 + p[1:0]] = ~a; v[0 +: 4] = u; v[0 + p[1:0]] = ~a; end
 assign o = v;
endmodule
