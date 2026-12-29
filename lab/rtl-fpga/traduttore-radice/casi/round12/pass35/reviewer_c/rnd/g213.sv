module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= b; end
 always_comb begin v[4 +: 4] = (a ^ a); y1 = a; v[4 +: 4] = ~p; v[4 +: 2] = a; v[5] = (a[0] ? b : b); v[4 +: 4] = (a[0] ? b : a); end
 always_comb begin v[0 +: 4] = (s[1] ? s : u); y0 = (p[0] ? b : u); for (int i=0; i<4; i++) y0[i%4] = v[0 + ((i + p) % 4)]; v[2] = ~u; end
 assign o = {v[3:0], v[7:4]};
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [7:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
