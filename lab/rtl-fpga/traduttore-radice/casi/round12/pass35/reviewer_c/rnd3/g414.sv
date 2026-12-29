module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= p ^ K; end
 always_comb begin v[6 +: 6] = a; y1 = s; y1[1:0] = f(v[6 + p[1:0]]); v[6 + p[1:0]] = ~a; end
 always_comb begin v[0 +: 6] = (b - b); y0 = ~b; y0[1:0] = f(v[0 +: 6]); v[3] = ~b; end
 assign o = {v[5:0], v[11:6]};
endmodule
