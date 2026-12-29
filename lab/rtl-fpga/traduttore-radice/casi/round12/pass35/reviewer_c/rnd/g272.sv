module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 always_ff @(posedge clk) begin if (u[1]) begin y0 <= y0 ^ (s + b); y0[1] <= v[0 + p[1:0]] ^ u[0]; if (p[0]) begin v[3] <= (a[0] ? a : s); for (int i=0; i<6; i++) v[0+i] <= b[i%4]; for (int i=0; i<6; i++) if (p[1:0] == i) v[0+i] <= a[0]; end end v[0] <= (u + u); if (s[0]) begin v[0 +: 3] <= (a[0] ? a : p); y0[1] <= v[2 +: 4] ^ a[0]; y0[1] <= v[1 +: 5] ^ a[0]; end v[1] <= (s[1] ? a : b); end
 always_ff @(posedge clk) begin y1[3] <= v[6 + p[1:0]] ^ a[0]; for (int i=0; i<6; i++) if (p[1:0] == i) v[6+i] <= a[0]; y1[0] <= v[6 +: 6] ^ u[0]; end
 assign o = v;
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [11:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
