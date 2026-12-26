// list_lp
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); logic [1:0][1:0][3:0] m; m = '{default: 4'(x)}; return m; endfunction localparam logic [31:0] P = f(3); assign g = P; endmodule
