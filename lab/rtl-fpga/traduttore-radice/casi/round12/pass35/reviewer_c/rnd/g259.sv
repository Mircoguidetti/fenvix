module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 always_comb begin v[4 +: 4] = s; y1 = ~a; v[6] = u; y1[1] = v[4 + p[1:0]] ^ u[0]; v[4 + p[0] +: 2] = (u < 3 ? a : a); y1[2] = v[5 +: 1] ^ a[0]; end
 always_comb begin v[0 +: 4] = (a[0] ? b : b); y0 = (a ^ u); y0[1] = v[0 + p[1:0]] ^ s[0]; y0[1:0] = f(v[0 +: 4]); end
 assign o = {v[3:0], v[7:4]};
endmodule
