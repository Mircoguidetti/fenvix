module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int mx(int A[3]); mx=A[0]; foreach(A[k]) if (A[k]>mx) mx=A[k]; endfunction localparam int W[3]='{3,9,5}; localparam int M=mx(W); wire [M-1:0] v; assign v='1; assign y=v; assign r=9'h1ff;

endmodule
