module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [15:0] o);
 logic [15:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 always_ff @(posedge clk) begin y1 <= y1 ^ (a - a); for (int i=0; i<8; i++) if (p[1:0] == i) v[8+i] <= a[0]; for (int i=0; i<8; i++) v[8+i] <= v[8+(i+1)%8]; v[15] <= (s[1] ? a : b); end
 always_ff @(posedge clk) begin y0[2] <= v[0 +: 8] ^ s[0]; v[0 + p[0] +: 2] <= ~u; for (int i=0; i<8; i++) if (p[1:0] == i) v[0+i] <= a[0]; end
 assign o = v;
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [15:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
