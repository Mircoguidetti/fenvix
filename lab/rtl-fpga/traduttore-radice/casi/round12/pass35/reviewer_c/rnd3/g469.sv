module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= b; end
 always_comb begin v[0 +: 6] = (a + a); y0 = ~a; y0[2] = v[0 + p[0] +: 2] ^ s[0]; v[0 +: 6] = a; if (p[0]) begin y0[2] = v[0 +: 6] ^ s[0]; y0[3:2] = a; if (b == 3) begin y0[3] = v[0 + p[1:0]] ^ s[0]; for (int i=0; i<6; i++) if (p[1:0] == i) v[0+i] = a[0]; end else begin y0[3:2] = (b | u); v[1 +: 5] = (s[1] ? a : u); end end else begin y0[0] = v[0 +: 3] ^ a[0]; if (b == 3) begin for (int i=0; i<6; i++) v[0+i] = a[i%4]; v[0 + p[1:0]] = (a | u); y0[2] = v[0 +: 2] ^ s[0]; end end v[0 +: 2] = (u < 3 ? p : a); end
 always_comb begin v[6 +: 6] = b; y1 = (p + p); y1[3] = v[7 +: 4] ^ s[0]; if (u[1]) begin v[6 +: 6] = a; y1[1:0] = f(v[6 +: 6]); v[9 +: 3] = a; end y1[1] = v[9 +: 1] ^ a[0]; end
 assign o = {v[5:0], v[11:6]};
endmodule
