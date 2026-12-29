module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= p ^ K; end
 always_latch if (s[0]) begin v[6 +: 6] = (a & b); y1 = 0; y1[1:0] = f(v[6 + p[0] +: 2]); v[7] = ~b; end
 always_latch if (clk) begin v[0 +: 6] = ~u; y0 = 0; y0[0] = v[0 + p[1:0]] ^ u[0]; if (b == 3) begin for (int i=0; i<6; i++) if (p[1:0] == i) v[0+i] = a[0]; v[3] = (a[0] ? p : b); end end
 assign o = v;
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [11:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
