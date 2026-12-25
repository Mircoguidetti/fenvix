module t(input clk, input signed [3:0] a, input [3:0] b, output [7:0] x, y, z, output signed [7:0] w); function automatic signed [3:0] f(input signed [3:0] i); return i + 1; endfunction function automatic logic [3:0] g(input signed [7:0] i); return i >>> 2; endfunction
 assign x = f(a); assign y = f(a) + b; assign z = g(a); assign w = f(b) * f(a); endmodule
