module t(input signed [7:0] a, input signed [3:0] m, input [7:0] b, output [15:0] q, output [15:0] r);
assign q = b + (a % m); assign r = b + (a / m);
endmodule
