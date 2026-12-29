module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= b; end
 always_comb begin v[6 +: 6] = (a & s); y1 = ~a; v[6 + p[0] +: 2] = a; v[6 +: 4] = (u < 3 ? a : b); end
 always_comb begin v[0 +: 6] = (b | u); y0 = a; v[0 +: 2] = a; for (int i=0; i<6; i++) y0[i%4] = v[0 + ((i + p) % 6)]; if (a[1]) begin v[0 +: 6] = u; y0[1:0] = f(v[0 +: 6]); end else begin y0[3:2] = (u < 3 ? b : a); y0[2] = v[2 +: 2] ^ u[0]; v[1 +: 1] = ~s; end end
 assign o = {v[5:0], v[11:6]};
endmodule
