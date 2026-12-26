// st1 string fn arg
module t(input [7:0] a, output [31:0] g, h); function automatic int f(input string s); if (s == "FAST") return 1; else if (s == "SLOW") return 2; return 3; endfunction parameter string M = "SLOW"; localparam P = f(M); assign g = P + a; assign h = a + 2; endmodule
