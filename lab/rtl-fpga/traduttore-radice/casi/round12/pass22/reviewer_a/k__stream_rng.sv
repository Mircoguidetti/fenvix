// stream_rng
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); logic [7:0] b; logic [15:0] r; b = x; r = 16'({<<{b}}); return r; endfunction for (genvar i = 0; i < (f(1) & 31) + 1; i++) assign g[i] = 1; assign g[31] = f(1) == 0; endmodule
