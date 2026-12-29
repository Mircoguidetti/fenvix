module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= s; end
 always_comb begin v[4 +: 4] = (b - b); y1 = (b & a); y1[0] = v[4 + p[1:0]] ^ u[0]; v[4 + p[1:0]] = ~a; v[4 + p[0] +: 2] = ~p; v[4 +: 4] = ~p; end
 always_comb begin v[0 +: 4] = b; y0 = ~b; y0[1] = v[0 +: 3] ^ u[0]; v[2 +: 2] = p; end
 assign o = v;
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [7:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
