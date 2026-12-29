module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 always_ff @(posedge clk) begin y0[3] <= v[0 + p[1:0]] ^ s[0]; v[0 + p[1:0]] <= b; y0[2] <= v[0 + p[1:0]] ^ s[0]; v[2 +: 1] <= ~a; end
 always_ff @(posedge clk) begin for (int i=0; i<6; i++) if (p[1:0] == i) v[6+i] <= a[0]; if (p[0]) begin y1[2] <= v[8] ^ a[0]; y1[2] <= v[7 +: 2] ^ u[0]; for (int i=0; i<6; i++) v[6+i] <= a[i%4]; y1[2] <= v[6 + p[1:0]] ^ u[0]; end y1 <= y1 ^ a; end
 assign o = {v[5:0], v[11:6]};
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [11:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
