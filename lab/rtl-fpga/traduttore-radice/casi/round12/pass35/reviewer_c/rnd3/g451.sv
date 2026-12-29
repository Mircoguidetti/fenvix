module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= b; end
 always_comb begin v[0 +: 4] = ~a; y0 = (b | s); v[0 + p[1:0]] = (u - b); v[0 + p[0] +: 2] = (a[0] ? b : p); y0[3:2] = ~a; end
 assign v[4 +: 4] = ((a ^ a) ^ b); assign y1 = (a + p);
 assign o = v;
endmodule
