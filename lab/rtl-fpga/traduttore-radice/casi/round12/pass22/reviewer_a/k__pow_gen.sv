// pow_gen
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); logic signed [7:0] s; s = x; return x[7:0] + s ** 2; endfunction if (f(255) == 0) assign g = 1; else assign g = 0; endmodule
