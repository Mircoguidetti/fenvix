module s(input logic [0:3] x, output [3:0] y); assign y = x; endmodule
module t(input [1:0] a, output [3:0] q);
s u(.x('{a[0], a[1], 1'b0, 1'b1}), .y(q));
endmodule
