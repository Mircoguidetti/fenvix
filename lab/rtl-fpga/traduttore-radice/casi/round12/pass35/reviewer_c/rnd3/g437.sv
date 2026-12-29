module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [15:0] o);
 logic [15:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= b; end
 always_ff @(posedge clk) begin v[8 + p[2:0]] <= a; v[8 + p[0] +: 2] <= (p ^ a); y1 <= y1 ^ ~a; end
 always_ff @(posedge clk) begin if (b == 3) begin y0[2] <= v[6] ^ s[0]; y0 <= y0 ^ a; v[5 +: 2] <= u; for (int i=0; i<8; i++) v[0+i] <= b[i%4]; end for (int i=0; i<8; i++) v[0+i] <= v[0+(i+1)%8]; y0[1] <= v[0 +: 8] ^ u[0]; end
 assign o = {v[7:0], v[15:8]};
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [15:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
