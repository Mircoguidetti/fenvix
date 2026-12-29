module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= s; end
 always_ff @(posedge clk) begin y1 <= y1 ^ ~u; v[6 + p[1:0]] <= (a & a); if (b == 3) begin v[6 +: 6] <= p; y1[0] <= v[6 +: 6] ^ a[0]; end else begin v[6 +: 5] <= (u & s); y1[0] <= v[6 + p[1:0]] ^ a[0]; for (int i=0; i<6; i++) v[6+i] <= v[6+(i+1)%6]; v[6 + p[1:0]] <= (a[0] ? a : a); end y1[3] <= v[6 + p[1:0]] ^ u[0]; end
 always_ff @(posedge clk) begin v[0 +: 6] <= s; y0[0] <= v[0 + p[0] +: 2] ^ s[0]; end
 assign o = v;
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [11:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
