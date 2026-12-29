module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= p ^ K; end
 always_comb begin v[6 +: 6] = ~b; y1 = a; y1[3:2] = b; v[6 + p[0] +: 2] = (u - a); y1[3:2] = s; end
 always_comb begin v[0 +: 6] = (a[0] ? b : b); y0 = (s + b); y0[0] = v[0 + p[1:0]] ^ a[0]; v[0 + p[0] +: 2] = p; y0[3] = v[1 +: 2] ^ a[0]; y0[1] = v[0 +: 3] ^ u[0]; end
 assign o = v;
endmodule
