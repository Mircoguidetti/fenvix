module s(input [7:0] x, input [7:0] d, output [7:0] y); assign y = x ^ d; endmodule
module t(input [7:0] d, output [7:0] q);
wire [7:0] w = 8'h0;
s u(.x(w / w), .d(d), .y(q));
endmodule
