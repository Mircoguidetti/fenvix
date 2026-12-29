module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 always_comb begin v[0 +: 6] = (b - a); y0 = ~a; y0[1:0] = f(v[0 +: 6]); y0[1] = v[2 +: 4] ^ u[0]; y0[1] = v[0 + p[1:0]] ^ s[0]; for (int i=0; i<6; i++) if (p[1:0] == i) v[0+i] = a[0]; end
 always_comb begin v[6 +: 6] = (a ^ u); y1 = ~b; v[6 +: 6] = ~b; y1[3:2] = (a + a); end
 assign o = v;
endmodule
