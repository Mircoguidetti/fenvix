module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= p ^ K; end
 always @(posedge clk) begin y1 = ~p; y1[1:0] = f(v[6 + p[1:0]]); if (b == 3) begin if (b == 3) begin v[6 +: 6] = b; y1[0] = v[8] ^ s[0]; v[6 +: 6] = b; y1[1] = v[6 + p[0] +: 2] ^ s[0]; end else begin v[6 +: 6] = ~s; v[6 + p[1:0]] = s; y1[1] = v[7 +: 5] ^ a[0]; end v[10] = a; end v[6 +: 1] = (p[0] ? a : u); if (p[0]) begin y1[1] = v[6 +: 6] ^ a[0]; if (s[0]) begin y1[1:0] = f(v[7 +: 2]); for (int i=0; i<6; i++) v[6+i] = s[i%4]; end y1[3] = v[6 + p[1:0]] ^ s[0]; v[7 +: 5] = (u < 3 ? b : u); end end
 always_latch if (clk) begin v[0 +: 6] = (b - s); y0 = 0; y0[0] = v[0 + p[1:0]] ^ s[0]; y0[3:2] = a; end
 assign o = v;
endmodule
