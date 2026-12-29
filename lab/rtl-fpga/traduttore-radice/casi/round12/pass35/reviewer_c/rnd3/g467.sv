module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 always_comb begin v[6 +: 6] = (a & p); y1 = (s[1] ? p : b); for (int i=0; i<6; i++) y1[i%4] = v[6 + ((i + p) % 6)]; v[9] = ~a; end
 always_comb begin v[0 +: 6] = (p & s); y0 = p; y0[3:2] = (u < 3 ? a : s); y0[1:0] = f(v[4]); v[0 +: 6] = ~a; end
 assign o = v;
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [11:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
