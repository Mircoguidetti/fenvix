module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= b; end
 always_comb begin v[6 +: 6] = (u ^ s); y1 = (a | b); if (p[0]) begin y1[1:0] = f(v[6 +: 6]); y1[2] = v[6 + p[1:0]] ^ u[0]; v[6 + p[0] +: 2] = (a ^ u); end y1[1:0] = f(v[7]); y1[3:2] = a; v[6 + p[1:0]] = ~a; end
 always_comb begin v[0 +: 6] = (p ^ s); y0 = (u + s); y0[1:0] = f(v[0 + p[0] +: 2]); if (a[1]) begin v[0 + p[0] +: 2] = (b ^ a); if (u[1]) begin v[0 +: 6] = ~a; for (int i=0; i<6; i++) if (p[1:0] == i) v[0+i] = a[0]; end y0[1] = v[0 + p[0] +: 2] ^ a[0]; y0[1:0] = f(v[0 + p[1:0]]); end v[0] = (a[0] ? a : u); end
 assign o = v;
endmodule
