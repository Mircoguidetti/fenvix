// case_x_rng
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); return x == 4'b1x00 ? 1 : 2; endfunction for (genvar i = 0; i < (f(8) & 31) + 1; i++) assign g[i] = 1; assign g[31] = f(8) == 0; endmodule
