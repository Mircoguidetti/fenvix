module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 always_comb begin v[6 +: 6] = a; y1 = (s[1] ? s : s); y1[3:2] = (s[1] ? a : p); y1[1:0] = f(v[6 +: 6]); end
 always_comb begin v[0 +: 6] = a; y0 = a; y0[1] = v[0 + p[0] +: 2] ^ u[0]; v[0 + p[1:0]] = (a | u); y0[1] = v[0 +: 6] ^ a[0]; end
 assign o = {v[5:0], v[11:6]};
endmodule
