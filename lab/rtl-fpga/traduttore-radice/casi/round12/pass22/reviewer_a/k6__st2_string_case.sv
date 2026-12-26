// st2 string case
module t(input [7:0] a, output [31:0] g, h); function automatic int f(input string s); case (s) "FAST": return 1; "SLOW": return 2; default: return 3; endcase endfunction parameter string M = "SLOW"; localparam P = f(M); assign g = P + a; assign h = a + 2; endmodule
