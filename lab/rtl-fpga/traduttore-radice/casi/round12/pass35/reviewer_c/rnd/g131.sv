module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 always_comb begin v[0 +: 6] = ~b; y0 = (a ^ b); y0[0] = v[1 +: 4] ^ s[0]; if (p[0]) begin v[0 +: 6] = ~u; y0[1:0] = f(v[0 +: 6]); end else begin v[2] = b; y0[1:0] = f(v[0 + p[0] +: 2]); v[2 +: 4] = (s | b); end v[0 + p[0] +: 2] = (a[0] ? b : a); y0[1] = v[0 + p[1:0]] ^ a[0]; end
 always_comb begin v[6 +: 6] = (a[0] ? a : u); y1 = (b ^ a); y1[0] = v[6 + p[0] +: 2] ^ u[0]; y1[1] = v[6 + p[0] +: 2] ^ s[0]; end
 assign o = v;
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [11:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
