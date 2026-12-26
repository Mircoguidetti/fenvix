// mask down below zero
module t(input [7:0] a, output [31:0] g, h); function automatic logic [7:0] mask(input int n); mask = 0; for (int i = 0; i < n; i++) mask[1 - i] = 1; endfunction localparam logic [7:0] M = mask(4); assign g = M; assign h = 3; endmodule
