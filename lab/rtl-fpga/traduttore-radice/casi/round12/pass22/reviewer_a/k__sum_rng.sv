// sum_rng
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); logic [3:0] m [2]; m[0] = x; m[1] = x; return m.sum(); endfunction for (genvar i = 0; i < (f(9) & 31) + 1; i++) assign g[i] = 1; assign g[31] = f(9) == 0; endmodule
