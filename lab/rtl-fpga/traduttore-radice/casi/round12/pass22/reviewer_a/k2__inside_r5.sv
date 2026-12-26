// inside_r5
module t(input [7:0] a, output [31:0] g, h); function automatic logic [31:0] f(input logic [31:0] x); logic signed [3:0] s; s = x; return s inside {5'd15, 5'd2}; endfunction assign g = f(a); assign h = a[3:0] == 15 || a[3:0] == 2; endmodule
