module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= p ^ K; end
 always_comb begin v[4 +: 4] = ~a; y1 = (a[0] ? b : a); for (int i=0; i<4; i++) v[4+i] = b[i%4]; v[4 +: 4] = ~p; v[4 +: 2] = (a + p); end
 always_latch if (clk) begin v[0 +: 4] = ~s; y0 = 0; v[0 +: 3] = u; v[0 + p[0] +: 2] = u; y0[1:0] = f(v[0 + p[1:0]]); if (a[1]) begin y0[1] = v[3] ^ u[0]; v[0 + p[1:0]] = (u < 3 ? u : p); end else begin v[0 + p[1:0]] = (u < 3 ? b : a); y0[0] = v[0] ^ s[0]; y0[3:2] = p; v[3] = s; end end
 assign o = v;
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [7:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
