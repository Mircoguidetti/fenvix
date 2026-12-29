module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= s; end
 always_ff @(posedge clk) begin y0[2] <= v[0 + p[1:0]] ^ a[0]; if (b == 3) begin v[3 +: 3] <= (a - p); y0 <= y0 ^ a; if (u[1]) begin y0[0] <= v[0 +: 6] ^ a[0]; for (int i=0; i<6; i++) v[0+i] <= v[0+(i+1)%6]; v[0 + p[1:0]] <= (a ^ b); for (int i=0; i<6; i++) if (p[1:0] == i) v[0+i] <= a[0]; end y0 <= y0 ^ (p[0] ? a : b); end v[5] <= (u < 3 ? b : u); end
 always_ff @(posedge clk) begin for (int i=0; i<6; i++) if (p[1:0] == i) v[6+i] <= a[0]; v[6 + p[1:0]] <= (p[0] ? a : a); v[6 + p[1:0]] <= ~b; y1 <= y1 ^ (a[0] ? b : b); end
 assign o = v;
endmodule
