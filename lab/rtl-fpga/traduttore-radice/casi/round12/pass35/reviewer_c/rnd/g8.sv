module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= p ^ K; end
 always_latch if (clk) begin v[0 +: 4] = ~b; y0 = 0; v[0 + p[1:0]] = s; for (int i=0; i<4; i++) if (p[1:0] == i) v[0+i] = a[0]; y0[3] = v[0 + p[0] +: 2] ^ u[0]; v[0 +: 4] = (u < 3 ? a : a); end
 always_ff @(posedge clk) begin if (b == 3) begin y1[1] <= v[4 + p[1:0]] ^ a[0]; if (u[1]) begin y1[1] <= v[4 +: 4] ^ s[0]; y1[3] <= v[6 +: 1] ^ u[0]; end else begin y1 <= y1 ^ u; y1 <= y1 ^ (s[1] ? b : a); v[5 +: 3] <= p; v[4 + p[0] +: 2] <= ~b; end y1 <= y1 ^ b; v[4 +: 1] <= (u - p); end v[5 +: 2] <= s; end
 assign o = v;
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [7:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
