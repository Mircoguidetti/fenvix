// cast_rng
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); logic [3:0][7:0] v; v = x; return 8'(v >> 4); endfunction for (genvar i = 0; i < (f(32'h12345678) & 31) + 1; i++) assign g[i] = 1; assign g[31] = f(32'h12345678) == 0; endmodule
