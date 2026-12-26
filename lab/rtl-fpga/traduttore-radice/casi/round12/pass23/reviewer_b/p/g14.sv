module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input int n); if (n<=1) return 1; else return n*f(n-1)-f(n-2); endfunction localparam K=f(5); logic [2:0] q=5; assign y=K; assign r=5*(4*(3*(2*1-1)-1)-(2*1-1))-(3*(2-1)-1);

endmodule
