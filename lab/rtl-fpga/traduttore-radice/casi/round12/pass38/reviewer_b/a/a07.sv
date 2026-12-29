module a07(input clk, input [511:0] a, input [511:0] b, input [8:0] s, input [1:0] op, output logic [511:0] y, output logic [9:0] pc, output logic [8:0] lo, output logic lt);
 logic [511:0] t;
 always_comb case (op) 0: t = a + b; 1: t = (a << s) | (b >> (10'd512 - s)); 2: t = $signed(a) >>> s; default: t = a - b; endcase
 always_ff @(posedge clk) begin y <= t; pc <= $countones(t); lo <= 0; for (int i = 511; i >= 0; i--) if (t[i]) lo <= 9'(i); lt <= $signed(a) < $signed(b); end
endmodule
