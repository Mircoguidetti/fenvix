// inside_rng
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); logic signed [3:0] s; s = x; return s inside {4'd15, 4'd2}; endfunction for (genvar i = 0; i < (f(15) & 31) + 1; i++) assign g[i] = 1; assign g[31] = f(15) == 0; endmodule
