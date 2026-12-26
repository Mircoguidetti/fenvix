// case_x_wid
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); return x == 4'b1x00 ? 1 : 2; endfunction wire [(f(8) & 63):0] w = '1; assign g = $bits(w); endmodule
