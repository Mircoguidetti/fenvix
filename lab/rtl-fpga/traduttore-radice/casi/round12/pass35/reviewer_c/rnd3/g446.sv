module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= s; end
 always_comb begin v[6 +: 6] = a; y1 = (a ^ u); y1[3] = v[6 +: 6] ^ u[0]; y1[1:0] = f(v[6 + p[1:0]]); y1[2] = v[6 +: 6] ^ s[0]; end
 always_comb begin v[0 +: 6] = (b | a); y0 = (b - a); y0[0] = v[1 +: 3] ^ s[0]; y0[2] = v[1] ^ a[0]; y0[2] = v[0 + p[0] +: 2] ^ u[0]; end
 assign o = v;
endmodule
