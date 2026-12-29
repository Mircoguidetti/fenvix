module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= p ^ K; end
 always_ff @(posedge clk) begin v[0 + p[0] +: 2] <= (a[0] ? b : b); v[0 + p[1:0]] <= (u < 3 ? a : b); end
 always_ff @(posedge clk) begin v[6 + p[1:0]] <= (p[0] ? u : a); if (s[0]) begin y1[3] <= v[8 +: 4] ^ a[0]; y1[2] <= v[7] ^ u[0]; v[6 +: 6] <= (u < 3 ? a : s); v[6 + p[1:0]] <= u; end y1 <= y1 ^ s; end
 assign o = v;
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [11:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
