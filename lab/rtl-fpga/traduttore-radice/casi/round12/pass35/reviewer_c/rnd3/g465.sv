module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 always_latch if (clk) begin v[0 +: 4] = (a & b); y0 = 0; if (b == 3) begin y0[0] = v[1 +: 2] ^ u[0]; v[0 + p[1:0]] = ~a; y0[1:0] = f(v[0 + p[0] +: 2]); v[0 + p[1:0]] = u; end v[2 +: 2] = (u < 3 ? a : u); y0[1:0] = f(v[3]); y0[2] = v[0 +: 4] ^ s[0]; end
 always_comb begin v[4 +: 4] = (u - p); y1 = ~p; y1[1:0] = f(v[4 + p[1:0]]); y1[3:2] = p; end
 assign o = v;
endmodule
