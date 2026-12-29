module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= s; end
 always_comb begin v[0 +: 6] = (s ^ u); y0 = p; v[0 + p[1:0]] = (u < 3 ? a : u); if (u[1]) begin y0[3] = v[0 + p[1:0]] ^ s[0]; if (s[0]) begin v[0 + p[1:0]] = ~p; y0[0] = v[0 + p[1:0]] ^ u[0]; for (int i=0; i<6; i++) if (p[1:0] == i) v[0+i] = a[0]; end else begin v[1 +: 1] = a; y0[1:0] = f(v[3 +: 2]); v[3 +: 3] = b; v[4 +: 1] = ~b; end if (p[0]) begin y0[0] = v[0 +: 1] ^ a[0]; for (int i=0; i<6; i++) v[0+i] = b[i%4]; for (int i=0; i<6; i++) if (p[1:0] == i) v[0+i] = a[0]; end v[0 +: 1] = (a | a); end end
 always_comb begin v[6 +: 6] = b; y1 = u; y1[3] = v[6 + p[1:0]] ^ a[0]; for (int i=0; i<6; i++) y1[i%4] = v[6 + ((i + p) % 6)]; y1[3:2] = (a[0] ? a : b); y1[1] = v[6 +: 4] ^ s[0]; end
 assign o = {v[5:0], v[11:6]};
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [11:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
