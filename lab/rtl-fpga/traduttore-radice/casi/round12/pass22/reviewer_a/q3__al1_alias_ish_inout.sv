// al1 alias-ish inout
module sub(inout [3:0] x, input [3:0] y); assign x = y; endmodule module t(input [7:0] a, output [7:0] g, h); wire [3:0] w; sub u(w, a[3:0]); assign g = w; assign h = a[3:0]; endmodule
