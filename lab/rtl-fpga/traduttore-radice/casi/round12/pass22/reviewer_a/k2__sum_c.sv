// sum_c
module t(input [7:0] a, output [31:0] g, h); function automatic logic [31:0] f(input logic [31:0] x); logic [3:0] m [2]; m[0] = x; m[1] = x; return m.sum(); endfunction localparam logic [31:0] P = f(9); assign g = P; assign h = 2; endmodule
