module t(input signed [7:0] v, input [15:0] u, output [15:0] y, z, w); assign y = u + 16'(v >> 2); assign z = u + 16'(v >>> 2);
assign w = 16'(u >> 2);  endmodule
