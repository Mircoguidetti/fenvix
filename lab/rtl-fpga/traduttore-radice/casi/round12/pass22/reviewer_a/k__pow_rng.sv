// pow_rng
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); logic signed [7:0] s; s = x; return x[7:0] + s ** 2; endfunction for (genvar i = 0; i < (f(255) & 31) + 1; i++) assign g[i] = 1; assign g[31] = f(255) == 0; endmodule
