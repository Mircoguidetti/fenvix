// casein_gen
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); logic signed [3:0] s; s = x; case (s) inside [-4'sd2:4'sd2]: return 1; default: return 0; endcase endfunction if (f(1) == 1) assign g = 1; else assign g = 0; endmodule
