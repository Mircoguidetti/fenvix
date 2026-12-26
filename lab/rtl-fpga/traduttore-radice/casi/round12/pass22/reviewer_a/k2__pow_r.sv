// pow_r
module t(input [7:0] a, output [31:0] g, h); function automatic logic [31:0] f(input logic [31:0] x); logic signed [7:0] s; s = x; return x[7:0] + s ** 2; endfunction assign g = f(a); assign h = 32'(a) + 32'(a) * a; endmodule
