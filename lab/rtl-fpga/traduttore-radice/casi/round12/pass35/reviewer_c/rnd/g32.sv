module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 assign v[4 +: 4] = (p | a); assign y1 = (b - b);
 always_comb begin v[0 +: 4] = (a[0] ? a : p); y0 = (a - a); v[0 + p[0] +: 2] = b; y0[3:2] = (a[0] ? s : a); v[0 + p[1:0]] = a; for (int i=0; i<4; i++) if (p[1:0] == i) v[0+i] = a[0]; end
 assign o = v;
endmodule
