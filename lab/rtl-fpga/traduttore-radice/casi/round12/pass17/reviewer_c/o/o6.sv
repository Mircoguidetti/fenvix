module dv #(parameter W = 32)(input signed [W-1:0] a, b, output signed [W-1:0] q); assign q = (b == 0) ? -1 : (a == {1'b1, {(W-1){1'b0}}} && b == -1) ? a : a / b; endmodule
module t(input clk, input signed [31:0] a, b, output signed [31:0] y, z); dv u(a, b, y); dv v(32'h80000000, -32'sd1, z); endmodule
