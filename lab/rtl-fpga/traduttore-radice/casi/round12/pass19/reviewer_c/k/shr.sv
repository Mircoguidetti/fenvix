module t(input signed [7:0] a, input [2:0] m, input [7:0] b, output [15:0] q, output r);
assign q = b | (a >>> m); assign r = (a >>> m) < b;
endmodule
