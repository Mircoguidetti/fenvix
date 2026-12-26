// pow_wid
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); logic signed [7:0] s; s = x; return x[7:0] + s ** 2; endfunction wire [(f(255) & 63):0] w = '1; assign g = $bits(w); endmodule
