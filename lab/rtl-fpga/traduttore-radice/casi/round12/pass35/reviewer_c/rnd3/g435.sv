module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 always_comb begin v[4 +: 4] = ~a; y1 = (s[1] ? a : a); if (s[0]) begin y1[0] = v[4 +: 4] ^ s[0]; v[4 + p[0] +: 2] = (a + b); end else begin v[5 +: 3] = (s[1] ? b : a); y1[1] = v[6 +: 2] ^ a[0]; v[4 +: 4] = ~p; y1[2] = v[4 + p[0] +: 2] ^ a[0]; end y1[0] = v[4 +: 4] ^ a[0]; y1[0] = v[6 +: 1] ^ u[0]; end
 always_comb begin v[0 +: 4] = p; y0 = s; y0[1] = v[2] ^ u[0]; y0[1:0] = f(v[1 +: 3]); end
 assign o = v;
endmodule
