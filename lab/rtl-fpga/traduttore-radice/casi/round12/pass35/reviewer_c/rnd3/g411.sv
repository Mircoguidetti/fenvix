module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 always_comb begin v[4 +: 4] = b; y1 = (a - u); y1[1:0] = f(v[4 +: 4]); y1[1] = v[4 + p[0] +: 2] ^ s[0]; y1[3] = v[4 + p[0] +: 2] ^ a[0]; end
 always_comb begin v[0 +: 4] = (a[0] ? a : b); y0 = (u & a); y0[1] = v[0 + p[1:0]] ^ a[0]; v[0 + p[0] +: 2] = (u ^ a); v[0 + p[1:0]] = (u < 3 ? p : a); v[1 +: 1] = (p[0] ? s : a); end
 assign o = v;
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [7:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
