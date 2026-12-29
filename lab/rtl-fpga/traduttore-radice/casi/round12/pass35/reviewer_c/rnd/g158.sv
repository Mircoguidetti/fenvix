module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [15:0] o);
 logic [15:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= s; end
 always_comb begin v[0 +: 8] = u; y0 = (a[0] ? a : b); v[0 + p[0] +: 2] = s; y0[3:2] = (a[0] ? a : p); end
 always_comb begin v[8 +: 8] = (s[1] ? b : p); y1 = ~a; v[8 + p[2:0]] = (u + s); y1[1:0] = f(v[9 +: 3]); end
 assign o = {v[7:0], v[15:8]};
endmodule
