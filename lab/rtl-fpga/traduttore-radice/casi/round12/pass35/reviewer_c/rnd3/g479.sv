module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= p ^ K; end
 always_comb begin v[6 +: 6] = ~p; y1 = a; y1[1:0] = f(v[6 + p[1:0]]); v[8 +: 4] = a; y1[3] = v[11] ^ u[0]; v[6] = (u < 3 ? b : p); end
 always_comb begin v[0 +: 6] = (b ^ a); y0 = (s[1] ? s : p); y0[3:2] = (a[0] ? p : b); for (int i=0; i<6; i++) v[0+i] = s[i%4]; v[1 +: 2] = a; for (int i=0; i<6; i++) y0[i%4] = v[0 + ((i + p) % 6)]; end
 assign o = {v[5:0], v[11:6]};
endmodule
