// stream_wid
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); logic [7:0] b; logic [15:0] r; b = x; r = 16'({<<{b}}); return r; endfunction wire [(f(1) & 63):0] w = '1; assign g = $bits(w); endmodule
