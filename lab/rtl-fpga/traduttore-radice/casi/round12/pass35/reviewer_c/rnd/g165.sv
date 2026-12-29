module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 assign v[4 +: 4] = ((p[0] ? a : b) + (b | b)); assign y1 = ~b;
 always_latch if (clk) begin v[0 +: 4] = (a & u); y0 = 0; if (p[0]) begin y0[1:0] = f(v[0 +: 4]); v[3] = (b + s); y0[1] = v[0 +: 2] ^ s[0]; v[0 + p[0] +: 2] = (s[1] ? a : b); end else begin for (int i=0; i<4; i++) if (p[1:0] == i) v[0+i] = a[0]; if (p[0]) begin y0[0] = v[1 +: 2] ^ a[0]; y0[1:0] = f(v[0 +: 4]); v[0 + p[0] +: 2] = (p[0] ? s : b); v[0 + p[0] +: 2] = (p[0] ? b : a); end end v[1] = (b | a); end
 assign o = v;
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [7:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
