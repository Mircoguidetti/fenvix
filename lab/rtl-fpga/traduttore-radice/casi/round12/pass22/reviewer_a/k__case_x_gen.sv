// case_x_gen
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); return x == 4'b1x00 ? 1 : 2; endfunction if (f(8) == 2) assign g = 1; else assign g = 0; endmodule
