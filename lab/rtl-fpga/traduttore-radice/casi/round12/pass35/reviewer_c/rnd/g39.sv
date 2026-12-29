module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 always_ff @(posedge clk) begin y1 <= y1 ^ ~a; y1 <= y1 ^ ~u; v[4 +: 3] <= b; v[4 + p[0] +: 2] <= (a - u); end
 always_comb begin v[0 +: 4] = (s - a); y0 = ~a; y0[0] = v[0 +: 4] ^ u[0]; y0[2] = v[0 + p[0] +: 2] ^ s[0]; y0[2] = v[0 + p[1:0]] ^ u[0]; end
 assign o = {v[3:0], v[7:4]};
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [7:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
