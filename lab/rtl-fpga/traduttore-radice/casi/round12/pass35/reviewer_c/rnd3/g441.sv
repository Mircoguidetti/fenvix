module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= s; end
 assign v[4 +: 4] = ((u < 3 ? a : s) - ~u); assign y1 = ~b;
 always_latch if (s[0]) begin v[0 +: 4] = (a[0] ? s : p); y0 = 0; for (int i=0; i<4; i++) if (p[1:0] == i) v[0+i] = a[0]; v[0 +: 3] = (b - a); for (int i=0; i<4; i++) y0[i%4] = v[0 + ((i + p) % 4)]; y0[3:2] = u; end
 assign o = v;
endmodule
