module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= b; end
 always_comb begin v[4 +: 4] = (a | b); y1 = (a[0] ? u : a); v[6] = (a[0] ? b : u); v[4 +: 4] = (p ^ s); end
 always_latch if (clk) begin v[0 +: 4] = a; y0 = 0; v[2] = (a[0] ? a : b); y0[1] = v[0] ^ a[0]; if (s[0]) begin v[0 + p[1:0]] = ~u; y0[3:2] = ~a; v[0 +: 1] = (u < 3 ? b : p); v[0 + p[1:0]] = (a | s); end else begin for (int i=0; i<4; i++) y0[i%4] = v[0 + ((i + p) % 4)]; y0[0] = v[0 + p[0] +: 2] ^ a[0]; end y0[1:0] = f(v[1 +: 1]); end
 assign o = v;
endmodule
