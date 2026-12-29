module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= p ^ K; end
 always_ff @(posedge clk) begin v[4 +: 4] <= (a[0] ? a : b); if (p[0]) begin v[4 + p[1:0]] <= (s[1] ? u : s); v[6] <= (p[0] ? b : a); y1[2] <= v[4 + p[0] +: 2] ^ s[0]; end end
 always_ff @(posedge clk) begin v[0 + p[0] +: 2] <= (u ^ b); y0[3] <= v[0 + p[1:0]] ^ u[0]; end
 assign o = v;
endmodule
