module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= p ^ K; end
 always_latch if (s[0]) begin v[0 +: 4] = a; y0 = 0; y0[2] = v[0 + p[0] +: 2] ^ s[0]; y0[2] = v[2 +: 2] ^ s[0]; end
 always_latch if (a[0]) begin v[4 +: 4] = p; y1 = 0; y1[2] = v[6] ^ u[0]; for (int i=0; i<4; i++) y1[i%4] = v[4 + ((i + p) % 4)]; y1[1:0] = f(v[4 + p[1:0]]); end
 assign o = v;
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [7:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
