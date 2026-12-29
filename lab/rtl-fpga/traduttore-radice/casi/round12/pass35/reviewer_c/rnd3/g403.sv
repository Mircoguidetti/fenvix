module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= b; end
 always_comb begin v[0 +: 4] = ~p; y0 = ~b; v[0 + p[0] +: 2] = ~b; for (int i=0; i<4; i++) y0[i%4] = v[0 + ((i + p) % 4)]; end
 always_comb begin v[4 +: 4] = a; y1 = ~b; v[5 +: 1] = ~u; y1[3] = v[4 + p[1:0]] ^ a[0]; if (s[0]) begin v[7] = (a[0] ? b : b); y1[1] = v[5] ^ u[0]; end if (s[0]) begin y1[1:0] = f(v[4 +: 4]); y1[3] = v[4 +: 2] ^ s[0]; v[4 + p[1:0]] = (a[0] ? a : p); end end
 assign o = v;
endmodule
