module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= s; end
 always_ff @(posedge clk) begin y0 <= y0 ^ (a + u); v[0 +: 1] <= a; if (s[0]) begin for (int i=0; i<4; i++) v[0+i] <= v[0+(i+1)%4]; if (s[0]) begin y0 <= y0 ^ (p - u); y0 <= y0 ^ (s & u); v[0 + p[1:0]] <= s; v[0] <= (u < 3 ? b : p); end else begin v[2] <= (p | u); y0[2] <= v[2] ^ u[0]; y0[1] <= v[0 + p[0] +: 2] ^ a[0]; y0[1] <= v[2] ^ s[0]; end end end
 always_ff @(posedge clk) begin v[4 +: 4] <= ~p; y1 <= y1 ^ (p[0] ? s : b); y1 <= y1 ^ (a & a); end
 assign o = v;
endmodule
