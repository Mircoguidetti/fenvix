module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= p ^ K; end
 always_comb begin v[0 +: 4] = ~u; y0 = (u + a); v[0 +: 4] = (a | u); v[0 +: 4] = (p[0] ? u : b); v[0 + p[0] +: 2] = ~a; end
 always_comb begin v[4 +: 4] = (s[1] ? u : u); y1 = b; y1[1:0] = f(v[4]); for (int i=0; i<4; i++) v[4+i] = b[i%4]; end
 assign o = v;
endmodule
