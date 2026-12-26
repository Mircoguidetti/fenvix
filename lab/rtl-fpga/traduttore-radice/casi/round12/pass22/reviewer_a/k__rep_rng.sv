// rep_rng
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); int n; n = 0; repeat (x[1:0] + 2'd2) n++; return n; endfunction for (genvar i = 0; i < (f(3) & 31) + 1; i++) assign g[i] = 1; assign g[31] = f(3) == 0; endmodule
