// inside_rng_r
module t(input [7:0] a, output [31:0] g, h); function automatic logic [31:0] f(input logic [31:0] x); logic signed [3:0] s; s = x; return s inside {[4'd10:4'd15]}; endfunction assign g = f(a); assign h = a[3:0] >= 10; endmodule
