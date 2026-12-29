module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 always_comb begin v[6 +: 6] = b; y1 = (a | a); v[6] = ~b; y1[3] = v[10] ^ s[0]; y1[1] = v[6 +: 6] ^ s[0]; y1[1] = v[7 +: 2] ^ u[0]; end
 always_comb begin v[0 +: 6] = a; y0 = (s[1] ? s : u); v[2 +: 2] = (u < 3 ? a : b); v[4 +: 2] = s; y0[3:2] = ~s; end
 assign o = {v[5:0], v[11:6]};
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [11:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
