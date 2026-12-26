// case_x_lp
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); return x == 4'b1x00 ? 1 : 2; endfunction localparam logic [31:0] P = f(8); assign g = P; endmodule
