// stream_gen
module t(input [7:0] a, output [31:0] g); function automatic logic [31:0] f(input logic [31:0] x); logic [7:0] b; logic [15:0] r; b = x; r = 16'({<<{b}}); return r; endfunction if (f(1) == 128) assign g = 1; else assign g = 0; endmodule
