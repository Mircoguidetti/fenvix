module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [15:0] o);
 logic [15:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= s; end
 always_comb begin v[0 +: 8] = ~b; y0 = (a & a); y0[3] = v[0 + p[0] +: 2] ^ s[0]; if (a[1]) begin y0[1] = v[0 +: 3] ^ u[0]; if (s[0]) begin y0[3] = v[7] ^ u[0]; v[2 +: 2] = p; v[0 +: 8] = u; end v[0 +: 8] = (b + a); end v[0 +: 8] = (u ^ b); end
 always_comb begin v[8 +: 8] = (a & a); y1 = ~b; v[8 + p[0] +: 2] = (s & a); v[8 +: 8] = ~p; if (a[1]) begin v[8 + p[2:0]] = ~b; v[8 +: 5] = (p[0] ? p : u); end end
 assign o = v;
endmodule
