module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= p ^ K; end
 always_comb begin v[0 +: 6] = (b - b); y0 = ~b; y0[3:2] = ~s; v[1 +: 2] = (a | a); y0[0] = v[0 + p[1:0]] ^ a[0]; end
 always_comb begin v[6 +: 6] = ~u; y1 = ~b; y1[2] = v[10] ^ u[0]; v[6 +: 6] = (u < 3 ? a : b); end
 assign o = {v[5:0], v[11:6]};
endmodule
