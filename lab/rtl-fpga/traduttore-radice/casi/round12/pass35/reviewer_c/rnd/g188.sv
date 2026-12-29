module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [15:0] o);
 logic [15:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 always_latch if (a[0]) begin v[0 +: 8] = a; y0 = 0; if (b == 3) begin v[5 +: 1] = (b - s); for (int i=0; i<8; i++) y0[i%4] = v[0 + ((i + p) % 8)]; v[0 + p[2:0]] = ~b; end v[0 + p[0] +: 2] = ~a; end
 always_comb begin v[8 +: 8] = (a[0] ? b : a); y1 = a; for (int i=0; i<8; i++) v[8+i] = a[i%4]; y1[3] = v[8 + p[0] +: 2] ^ a[0]; end
 assign o = v;
endmodule
