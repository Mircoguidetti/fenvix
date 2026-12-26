module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input int n); int k; k=n; f=k++ + k*10; f=f*100+k; endfunction localparam K=f(2); assign y=K; assign r=3203;

endmodule
