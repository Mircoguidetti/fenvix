module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= p ^ K; end
 always_comb begin v[0 +: 6] = (p[0] ? s : u); y0 = (b & s); v[0 + p[1:0]] = (b | p); y0[3:2] = b; y0[0] = v[0 +: 6] ^ s[0]; end
 always_comb begin v[6 +: 6] = ~s; y1 = (a[0] ? b : u); v[6 +: 6] = (b | b); for (int i=0; i<6; i++) if (p[1:0] == i) v[6+i] = a[0]; end
 assign o = v;
endmodule
