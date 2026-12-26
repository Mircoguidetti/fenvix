//# p10
module t(input clk, input [3:0] a, b, input signed [3:0] c, output [7:0] o, p, q, r, s, output [3:0] u); assign o = ~a, p = -a, q = ~a == 4'hf, r = c >>> 1, s = $signed(c >>> a[1:0]) , u = {c < 0, c < 4'd0, c < a, &c}; endmodule
