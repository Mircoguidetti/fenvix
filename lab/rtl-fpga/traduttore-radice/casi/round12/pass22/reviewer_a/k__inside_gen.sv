// inside_gen
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); logic signed [3:0] s; s = x; return s inside {4'd15, 4'd2}; endfunction if (f(15) == 1) assign g = 1; else assign g = 0; endmodule
