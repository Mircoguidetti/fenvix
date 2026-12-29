module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= b; end
 always_comb begin v[0 +: 6] = ~s; y0 = (a ^ b); y0[1] = v[0 + p[1:0]] ^ s[0]; v[4] = (s[1] ? p : a); y0[2] = v[0 + p[1:0]] ^ u[0]; v[0 +: 6] = b; end
 always_comb begin v[6 +: 6] = ~b; y1 = (a[0] ? b : s); v[6 +: 6] = ~u; for (int i=0; i<6; i++) y1[i%4] = v[6 + ((i + p) % 6)]; if (b == 3) begin y1[0] = v[7 +: 4] ^ a[0]; y1[1] = v[6 +: 6] ^ u[0]; end else begin v[6 + p[1:0]] = (s - a); y1[1:0] = f(v[6 + p[1:0]]); end y1[1:0] = f(v[6 +: 2]); end
 assign o = v;
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [11:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
