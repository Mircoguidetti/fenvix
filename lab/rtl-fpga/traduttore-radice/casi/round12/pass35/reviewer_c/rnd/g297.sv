module m #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [15:0] o);
 logic [15:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= p ^ K; end
 always_ff @(posedge clk) begin v[0 +: 8] <= (s[1] ? p : u); v[3 +: 4] <= ~a; end
 always_ff @(posedge clk) begin v[8 + p[0] +: 2] <= ~p; for (int i=0; i<8; i++) v[8+i] <= v[8+(i+1)%8]; y1[0] <= v[8 + p[2:0]] ^ a[0]; y1[3] <= v[8 +: 8] ^ u[0]; end
 assign o = {v[7:0], v[15:8]};
endmodule
module t(input clk, input [3:0] a, b, input [2:0] p, output [3:0] y0, y1, z0, z1, output [15:0] o, q); m #(0) i(.*); m #(3) j(.clk, .a(b), .b(y0), .p, .y0(z0), .y1(z1), .o(q)); endmodule
