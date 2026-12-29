module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= b; end
 always_comb begin v[0 +: 4] = ~b; y0 = (u + b); y0[2] = v[0 + p[1:0]] ^ s[0]; v[0 + p[0] +: 2] = ~s; for (int i=0; i<4; i++) v[0+i] = s[i%4]; end
 always_comb begin v[4 +: 4] = u; y1 = (u & p); v[4 +: 3] = ~s; v[4 + p[1:0]] = ~u; v[4 +: 4] = (a[0] ? u : u); end
 assign o = v;
endmodule
