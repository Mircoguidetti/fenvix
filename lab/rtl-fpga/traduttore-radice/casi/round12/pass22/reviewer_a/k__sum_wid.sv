// sum_wid
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); logic [3:0] m [2]; m[0] = x; m[1] = x; return m.sum(); endfunction wire [(f(9) & 63):0] w = '1; assign g = $bits(w); endmodule
