module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 always_latch if (!clk) begin v[0 +: 4] = ~p; y0 = 0; y0[2] = v[0 + p[0] +: 2] ^ s[0]; y0[1:0] = f(v[1 +: 3]); end
 always_latch if (s[0]) begin v[4 +: 4] = ~u; y1 = 0; v[4 +: 4] = (p & a); y1[3:2] = ~p; if (b == 3) begin y1[3:2] = b; y1[1:0] = f(v[4 +: 4]); if (s[0]) begin y1[1:0] = f(v[7]); y1[1:0] = f(v[4 + p[1:0]]); v[4 +: 4] = b; v[4 + p[0] +: 2] = s; end end else begin y1[1] = v[4 +: 3] ^ s[0]; for (int i=0; i<4; i++) if (p[1:0] == i) v[4+i] = a[0]; end end
 assign o = v;
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [7:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
