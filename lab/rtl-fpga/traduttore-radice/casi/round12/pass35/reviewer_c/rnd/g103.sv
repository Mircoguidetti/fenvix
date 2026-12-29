module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [15:0] o);
 logic [15:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= p ^ K; end
 always_comb begin v[8 +: 8] = (a - b); y1 = ~b; v[8 + p[2:0]] = ~a; y1[3:2] = a; for (int i=0; i<8; i++) v[8+i] = b[i%4]; y1[3] = v[15] ^ s[0]; end
 always_comb begin v[0 +: 8] = (s | p); y0 = (p[0] ? a : a); for (int i=0; i<8; i++) y0[i%4] = v[0 + ((i + p) % 8)]; for (int i=0; i<8; i++) v[0+i] = b[i%4]; end
 assign o = v;
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [15:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
