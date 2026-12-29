module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= b; end
 always_ff @(posedge clk) begin y1[2] <= v[9] ^ u[0]; y1[1] <= v[6 + p[1:0]] ^ s[0]; y1 <= y1 ^ (p[0] ? p : u); y1[2] <= v[6 + p[1:0]] ^ a[0]; end
 always_ff @(posedge clk) begin y0[0] <= v[2] ^ s[0]; if (p[0]) begin y0[1] <= v[0 + p[0] +: 2] ^ s[0]; if (u[1]) begin v[0] <= (p[0] ? a : u); v[2 +: 1] <= (b + a); end else begin v[5] <= ~b; v[0 +: 6] <= ~p; y0 <= y0 ^ (p[0] ? s : b); end v[2 +: 3] <= (p[0] ? s : s); end end
 assign o = v;
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [11:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
