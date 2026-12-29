module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [15:0] o);
 logic [15:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= b; end
 always_comb begin v[8 +: 8] = (p[0] ? a : p); y1 = (a[0] ? a : s); y1[3:2] = ~b; y1[2] = v[13] ^ u[0]; v[9 +: 3] = ~b; if (u[1]) begin v[14] = (a[0] ? b : s); y1[3:2] = (p ^ a); y1[2] = v[8 + p[0] +: 2] ^ u[0]; end else begin y1[2] = v[12 +: 4] ^ s[0]; y1[2] = v[8 + p[0] +: 2] ^ u[0]; end end
 always_comb begin v[0 +: 8] = (s + p); y0 = p; y0[3:2] = b; if (u[1]) begin for (int i=0; i<8; i++) if (p[1:0] == i) v[0+i] = a[0]; v[0 + p[0] +: 2] = (u < 3 ? p : b); end else begin for (int i=0; i<8; i++) y0[i%4] = v[0 + ((i + p) % 8)]; y0[1:0] = f(v[0 + p[2:0]]); y0[1:0] = f(v[0 + p[2:0]]); end end
 assign o = {v[7:0], v[15:8]};
endmodule
