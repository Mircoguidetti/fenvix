module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 always_ff @(posedge clk) begin v[4 + p[1:0]] <= b; y1[0] <= v[5 +: 3] ^ s[0]; v[4 +: 4] <= (s[1] ? u : p); end
 always_comb begin v[0 +: 4] = ~p; y0 = u; v[0 +: 4] = ~a; v[0 + p[1:0]] = (p[0] ? s : b); y0[1:0] = f(v[0 +: 4]); v[0 + p[1:0]] = (s ^ b); end
 assign o = {v[3:0], v[7:4]};
endmodule
