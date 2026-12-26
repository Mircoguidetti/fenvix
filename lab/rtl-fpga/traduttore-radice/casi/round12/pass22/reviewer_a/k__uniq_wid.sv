// uniq_wid
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); int r; r = 0; unique if (x[0]) r = 1; else if (x[1]) r = 2; else r = 3; return r; endfunction wire [(f(3) & 63):0] w = '1; assign g = $bits(w); endmodule
