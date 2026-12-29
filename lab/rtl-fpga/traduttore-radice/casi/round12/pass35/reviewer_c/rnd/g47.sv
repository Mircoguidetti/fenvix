module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 always @(posedge clk) begin y1 = (s[1] ? b : b); y1[0] = v[6 + p[1:0]] ^ u[0]; for (int i=0; i<6; i++) y1[i%4] = v[6 + ((i + p) % 6)]; y1[1] = v[6 + p[1:0]] ^ u[0]; end
 assign v[0 +: 6] = (u < 3 ? (s[1] ? s : b) : (a & u)); assign y0 = a;
 assign o = v;
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [11:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
