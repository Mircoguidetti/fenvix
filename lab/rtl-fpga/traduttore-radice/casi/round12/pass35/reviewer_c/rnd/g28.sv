module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 always_ff @(posedge clk) begin y1 <= y1 ^ (a ^ b); for (int i=0; i<4; i++) if (p[1:0] == i) v[4+i] <= a[0]; y1 <= y1 ^ ~b; end
 assign v[0 +: 4] = (a[0] ? ~a : b); assign y0 = (u < 3 ? p : b);
 assign o = v;
endmodule
