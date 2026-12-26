module w #(parameter P = 0)(output [15:0] q, output n); assign q = $bits(P); assign n = P - 8 < 0; endmodule
module top(output [15:0] p, q, output pn, qn); w #(5) u(p, pn); w #(4'd5) v(q, qn); endmodule
