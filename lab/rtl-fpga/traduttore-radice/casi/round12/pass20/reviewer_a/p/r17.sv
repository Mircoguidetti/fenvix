
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function automatic int f(input int n); if (n <= 1) return 1; return n * f(n - 1); endfunction localparam F = f(5); assign o = F + a; assign e = 120 + a;
endmodule
