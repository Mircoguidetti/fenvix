module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input int n); int c; c=0; for (int k=0;k<n;k++) begin if (k==2) continue; if (k==5) break; c+=k; end return c; endfunction localparam K=f(9); assign y=K; assign r=8;

endmodule
