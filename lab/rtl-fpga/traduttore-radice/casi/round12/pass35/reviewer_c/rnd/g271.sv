module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 always_comb begin v[0 +: 6] = b; y0 = (b & b); for (int i=0; i<6; i++) v[0+i] = b[i%4]; y0[1:0] = f(v[0 + p[1:0]]); y0[3:2] = (u ^ s); y0[1:0] = f(v[0 +: 6]); end
 always_comb begin v[6 +: 6] = b; y1 = a; y1[3:2] = ~s; y1[1] = v[6] ^ u[0]; end
 assign o = v;
endmodule
