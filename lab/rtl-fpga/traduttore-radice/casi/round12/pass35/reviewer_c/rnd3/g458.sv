module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= p ^ K; end
 always_ff @(posedge clk) begin if (b == 3) begin for (int i=0; i<4; i++) v[0+i] <= v[0+(i+1)%4]; v[0 + p[1:0]] <= (s[1] ? b : p); v[0 + p[1:0]] <= (u < 3 ? u : b); end else begin v[0 + p[0] +: 2] <= (a[0] ? b : a); v[0 + p[0] +: 2] <= u; v[0 + p[0] +: 2] <= (u < 3 ? a : b); y0[0] <= v[0 + p[0] +: 2] ^ u[0]; end y0[2] <= v[1 +: 3] ^ u[0]; y0[0] <= v[0 + p[0] +: 2] ^ u[0]; v[1 +: 2] <= ~a; end
 always_ff @(posedge clk) begin y1 <= y1 ^ b; for (int i=0; i<4; i++) if (p[1:0] == i) v[4+i] <= a[0]; end
 assign o = v;
endmodule
