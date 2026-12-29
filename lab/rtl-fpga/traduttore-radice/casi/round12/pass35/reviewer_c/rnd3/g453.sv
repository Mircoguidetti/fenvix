module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= s; end
 always_comb begin v[0 +: 4] = ~b; y0 = a; v[3] = (s + p); v[0 +: 4] = (u < 3 ? b : u); y0[1:0] = f(v[0 +: 4]); end
 always_comb begin v[4 +: 4] = (p - u); y1 = b; for (int i=0; i<4; i++) y1[i%4] = v[4 + ((i + p) % 4)]; v[4 +: 3] = (b - u); y1[2] = v[4 +: 2] ^ a[0]; if (s[0]) begin v[4] = (s[1] ? a : b); y1[1] = v[5 +: 3] ^ s[0]; v[5 +: 1] = b; end end
 assign o = {v[3:0], v[7:4]};
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [7:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
