




module p6(input signed [15:0] a, input signed [3:0] b, output [7:0] r); function automatic logic [3:0] f(input signed [15:0] x, input signed [3:0] y); return x ** y; endfunction assign r = f(a, b); endmodule











