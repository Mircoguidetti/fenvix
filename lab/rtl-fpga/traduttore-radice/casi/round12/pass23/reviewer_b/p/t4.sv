module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input int n); begin: B for(int k=0;k<n;k++) begin f=k; if(k==3) disable B; end end endfunction localparam K=f(9); assign y=K; assign r=3;

endmodule
