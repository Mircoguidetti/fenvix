module s(input [7:0] x, output [7:0] y); assign y = x; endmodule
module t(input [3:0] a, output [7:0] q);
s u(.x(8'({<<{a}})), .y(q));
endmodule
