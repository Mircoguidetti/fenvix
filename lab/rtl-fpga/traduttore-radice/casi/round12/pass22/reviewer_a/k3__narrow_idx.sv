// narrow idx
module t(input [7:0] a, output [31:0] g, h); function automatic logic [7:0] mask(input logic [3:0] n); mask = 0; mask[n] = 1; endfunction localparam logic [7:0] M = mask(9); assign g = M; assign h = 0; endmodule
