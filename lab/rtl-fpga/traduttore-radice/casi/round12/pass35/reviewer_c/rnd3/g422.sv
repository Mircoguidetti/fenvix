module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= p ^ K; end
 always_latch if (!clk) begin v[0 +: 6] = ~p; y0 = 0; y0[3:2] = (u < 3 ? p : s); for (int i=0; i<6; i++) y0[i%4] = v[0 + ((i + p) % 6)]; v[0 + p[1:0]] = (u < 3 ? a : a); v[0 + p[1:0]] = b; end
 always_latch if (a[0]) begin v[6 +: 6] = u; y1 = 0; v[6 + p[1:0]] = (a[0] ? p : s); y1[0] = v[6 +: 6] ^ u[0]; y1[2] = v[7] ^ a[0]; end
 assign o = v;
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [11:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
