module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [15:0] o);
 logic [15:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= b; end
 always_comb begin v[0 +: 8] = (b ^ u); y0 = p; for (int i=0; i<8; i++) y0[i%4] = v[0 + ((i + p) % 8)]; v[2 +: 3] = (p | b); end
 always_comb begin v[8 +: 8] = (p | a); y1 = (a[0] ? a : s); for (int i=0; i<8; i++) y1[i%4] = v[8 + ((i + p) % 8)]; v[8 + p[2:0]] = u; y1[3] = v[8 + p[2:0]] ^ a[0]; end
 assign o = v;
endmodule
