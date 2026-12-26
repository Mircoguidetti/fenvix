// list_rng
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); logic [1:0][1:0][3:0] m; m = '{default: 4'(x)}; return m; endfunction for (genvar i = 0; i < (f(3) & 31) + 1; i++) assign g[i] = 1; assign g[31] = f(3) == 0; endmodule
