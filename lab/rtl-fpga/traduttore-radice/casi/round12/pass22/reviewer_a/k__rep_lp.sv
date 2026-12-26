// rep_lp
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); int n; n = 0; repeat (x[1:0] + 2'd2) n++; return n; endfunction localparam logic [31:0] P = f(3); assign g = P; endmodule
