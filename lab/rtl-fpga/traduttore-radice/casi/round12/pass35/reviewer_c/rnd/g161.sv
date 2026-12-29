module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [15:0] o);
 logic [15:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= p ^ K; end
 always_comb begin v[8 +: 8] = (a[0] ? u : p); y1 = ~b; y1[1] = v[10 +: 6] ^ u[0]; v[8 + p[2:0]] = (s[1] ? b : s); y1[1] = v[8 +: 8] ^ a[0]; v[9 +: 2] = (u < 3 ? a : p); end
 always_comb begin v[0 +: 8] = ~a; y0 = b; y0[3] = v[0 + p[2:0]] ^ u[0]; v[0 + p[2:0]] = (p | b); v[0 +: 7] = a; end
 assign o = v;
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [15:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
