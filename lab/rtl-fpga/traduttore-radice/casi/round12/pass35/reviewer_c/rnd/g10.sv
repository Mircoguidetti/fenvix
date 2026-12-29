module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [15:0] o);
 logic [15:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= b; end
 always_comb begin v[8 +: 8] = (b ^ s); y1 = ~p; y1[2] = v[8 + p[0] +: 2] ^ a[0]; y1[1:0] = f(v[8 +: 8]); v[8 +: 5] = (b + b); end
 always_latch if (clk) begin v[0 +: 8] = s; y0 = 0; y0[0] = v[0 +: 6] ^ s[0]; y0[1:0] = f(v[0 + p[2:0]]); y0[2] = v[0 + p[0] +: 2] ^ s[0]; y0[2] = v[0 + p[2:0]] ^ a[0]; end
 assign o = v;
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [15:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
