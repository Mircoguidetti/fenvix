//# imp
module t(input clk, input [7:0] a, output [7:0] o); assign w = a[1:0]; assign o = {8{w}}; s u(.x(a), .y(yy)); assign v = yy; endmodule
module s(input [7:0] x, output [7:0] y); assign y = x; endmodule
