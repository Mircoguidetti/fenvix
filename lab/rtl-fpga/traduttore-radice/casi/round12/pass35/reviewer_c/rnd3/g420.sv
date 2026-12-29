module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= b; end
 assign v[4 +: 4] = (s[1] ? a : ~s); assign y1 = (p | a);
 always_comb begin v[0 +: 4] = (a + a); y0 = (p | p); v[1 +: 2] = a; y0[0] = v[0 + p[0] +: 2] ^ u[0]; v[2 +: 2] = a; if (p[0]) begin v[0 + p[1:0]] = ~a; y0[3] = v[0 + p[1:0]] ^ a[0]; y0[1:0] = f(v[1 +: 3]); y0[1] = v[0 +: 4] ^ s[0]; end else begin v[0 +: 4] = (a & a); y0[3:2] = (a & a); end end
 assign o = {v[3:0], v[7:4]};
endmodule
