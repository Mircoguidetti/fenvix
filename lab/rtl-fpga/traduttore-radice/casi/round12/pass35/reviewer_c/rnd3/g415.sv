module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= p ^ K; end
 always_latch if (a[0]) begin v[0 +: 6] = u; y0 = 0; v[5 +: 1] = ~a; y0[1:0] = f(v[0 + p[0] +: 2]); y0[3:2] = s; end
 always_comb begin v[6 +: 6] = ~u; y1 = (s[1] ? b : b); y1[3:2] = (a ^ p); v[6 + p[1:0]] = (a | u); y1[3:2] = (b + s); v[6 +: 5] = (a - a); end
 assign o = {v[5:0], v[11:6]};
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [11:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
