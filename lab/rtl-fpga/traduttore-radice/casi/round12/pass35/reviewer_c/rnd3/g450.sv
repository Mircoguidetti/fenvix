module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= b; end
 always_comb begin v[0 +: 4] = u; y0 = a; v[2 +: 2] = a; v[2 +: 1] = (p[0] ? a : p); y0[3] = v[0 + p[0] +: 2] ^ s[0]; end
 always_comb begin v[4 +: 4] = ~s; y1 = (a ^ p); if (b == 3) begin y1[3:2] = (a[0] ? a : a); v[4 +: 4] = (s[1] ? s : s); end else begin y1[2] = v[4 +: 3] ^ a[0]; y1[2] = v[5 +: 2] ^ u[0]; end y1[3:2] = ~u; y1[1] = v[4 + p[1:0]] ^ s[0]; if (b == 3) begin y1[0] = v[4 + p[0] +: 2] ^ a[0]; for (int i=0; i<4; i++) if (p[1:0] == i) v[4+i] = a[0]; y1[0] = v[5] ^ s[0]; y1[1:0] = f(v[4 +: 4]); end else begin y1[1:0] = f(v[7 +: 1]); v[4 +: 4] = (s | u); end end
 assign o = v;
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [7:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
