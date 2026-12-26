// cast_wid
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); logic [3:0][7:0] v; v = x; return 8'(v >> 4); endfunction wire [(f(32'h12345678) & 63):0] w = '1; assign g = $bits(w); endmodule
