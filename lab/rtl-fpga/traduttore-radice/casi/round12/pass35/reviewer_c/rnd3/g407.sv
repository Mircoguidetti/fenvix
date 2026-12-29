module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [15:0] o);
 logic [15:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= s; end
 always_comb begin v[8 +: 8] = p; y1 = ~s; y1[0] = v[10 +: 2] ^ a[0]; y1[1] = v[8 +: 8] ^ s[0]; y1[0] = v[8 +: 8] ^ a[0]; end
 always_comb begin v[0 +: 8] = a; y0 = a; v[0 + p[0] +: 2] = u; if (u[1]) begin v[0 +: 8] = (p[0] ? b : a); y0[3:2] = (p[0] ? p : b); v[0 + p[2:0]] = (a[0] ? s : p); end end
 assign o = v;
endmodule
