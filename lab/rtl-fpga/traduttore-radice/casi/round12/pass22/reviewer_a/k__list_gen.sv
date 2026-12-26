// list_gen
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); logic [1:0][1:0][3:0] m; m = '{default: 4'(x)}; return m; endfunction if (f(3) == 32'h3333) assign g = 1; else assign g = 0; endmodule
