module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= b; end
 always_ff @(posedge clk) begin if (b == 3) begin v[6 + p[1:0]] <= ~s; if (s[0]) begin for (int i=0; i<6; i++) v[6+i] <= a[i%4]; v[6 +: 6] <= ~s; for (int i=0; i<6; i++) v[6+i] <= v[6+(i+1)%6]; y1[0] <= v[6 + p[1:0]] ^ s[0]; end end else begin y1[2] <= v[6 + p[1:0]] ^ a[0]; y1 <= y1 ^ b; y1 <= y1 ^ (s + a); end y1[1] <= v[6 + p[0] +: 2] ^ a[0]; end
 always_ff @(posedge clk) begin v[3 +: 3] <= a; y0[1] <= v[2 +: 2] ^ u[0]; v[0] <= ~u; end
 assign o = v;
endmodule
