module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function logic [7:0] f(input integer n); integer k; begin f=0; for(k=0;k<8;k=k+1) if(k>=n) f[k]=1; else f[k+8]=1; end endfunction localparam [7:0] K=f(3); assign y=K; assign r=8'hf8;

endmodule
