// n7 task local named like port of the caller
module t(input [7:0] a, output logic [7:0] g, h); function automatic [7:0] f(input [7:0] b); logic [7:0] a; a = b + 1; return a; endfunction assign g = f(a) + a; assign h = a + a + 1; endmodule
