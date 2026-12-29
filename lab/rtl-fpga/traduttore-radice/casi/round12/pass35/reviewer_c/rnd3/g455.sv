module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [15:0] o);
 logic [15:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= s; end
 always_comb begin v[8 +: 8] = (s[1] ? b : u); y1 = b; y1[2] = v[9 +: 7] ^ u[0]; y1[2] = v[8 + p[0] +: 2] ^ s[0]; if (s[0]) begin y1[2] = v[13 +: 3] ^ s[0]; v[8 +: 8] = (b | p); if (a[1]) begin v[8 + p[0] +: 2] = (a - s); v[11 +: 5] = b; v[8 +: 8] = (s[1] ? a : b); end else begin y1[2] = v[9 +: 1] ^ u[0]; for (int i=0; i<8; i++) if (p[1:0] == i) v[8+i] = a[0]; y1[3] = v[8 + p[2:0]] ^ a[0]; end end else begin y1[0] = v[8 + p[2:0]] ^ u[0]; y1[1:0] = f(v[8 + p[2:0]]); v[8 +: 8] = (b | a); v[8 + p[2:0]] = (p ^ s); end end
 always_latch if (s[0]) begin v[0 +: 8] = ~s; y0 = 0; y0[2] = v[0 +: 8] ^ u[0]; v[1 +: 3] = u; end
 assign o = v;
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [15:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
