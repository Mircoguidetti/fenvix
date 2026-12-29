module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [15:0] o);
 logic [15:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= s; end
 always_comb begin v[0 +: 8] = (u + b); y0 = a; y0[3:2] = (u < 3 ? b : b); v[0 + p[2:0]] = a; y0[2] = v[0 + p[0] +: 2] ^ u[0]; y0[1] = v[1 +: 5] ^ u[0]; end
 always @(posedge clk) begin y1 = (b | u); y1[0] = v[10 +: 4] ^ u[0]; for (int i=0; i<8; i++) y1[i%4] = v[8 + ((i + p) % 8)]; v[8] = (a | u); for (int i=0; i<8; i++) y1[i%4] = v[8 + ((i + p) % 8)]; end
 assign o = {v[7:0], v[15:8]};
endmodule
