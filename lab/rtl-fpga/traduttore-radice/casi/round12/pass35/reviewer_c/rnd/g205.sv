module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= b; end
 always_latch if (clk) begin v[0 +: 6] = a; y0 = 0; v[0 + p[1:0]] = (b & a); v[0 + p[1:0]] = (s[1] ? a : s); y0[3:2] = (p + b); y0[1:0] = f(v[0 + p[1:0]]); end
 assign v[6 +: 6] = ((a[0] ? p : b) + (s - b)); assign y1 = (p[0] ? p : p);
 assign o = v;
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [11:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
