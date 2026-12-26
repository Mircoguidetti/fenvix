// rep_wid
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); int n; n = 0; repeat (x[1:0] + 2'd2) n++; return n; endfunction wire [(f(3) & 63):0] w = '1; assign g = $bits(w); endmodule
