// we2 inside wildcard in const fn
module t(input [7:0] a, output [31:0] g, h); function automatic int f(input logic [3:0] x); return x inside {4'b1??0}; endfunction localparam P = f(4'b1100); assign g = P; assign h = 1; endmodule
