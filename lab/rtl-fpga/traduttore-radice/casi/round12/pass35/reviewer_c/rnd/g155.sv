module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [15:0] o);
 logic [15:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= p ^ K; end
 always_comb begin v[8 +: 8] = ~a; y1 = (p[0] ? u : a); v[8 +: 8] = ~s; y1[3] = v[11] ^ u[0]; y1[0] = v[8 + p[2:0]] ^ s[0]; end
 always_comb begin v[0 +: 8] = b; y0 = b; v[0 + p[2:0]] = (p + a); v[5] = u; if (b == 3) begin v[0 + p[0] +: 2] = ~b; y0[3] = v[0 + p[2:0]] ^ a[0]; end else begin y0[2] = v[6 +: 1] ^ u[0]; for (int i=0; i<8; i++) v[0+i] = a[i%4]; v[5] = (a[0] ? s : s); end v[0 +: 8] = p; end
 assign o = v;
endmodule
