module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input logic [1:0] n); f=0; repeat(n+2'd1) f=f+1; endfunction assign y=f(a[1:0]); logic [1:0] z; assign z=a[1:0]+1; assign r=z;

endmodule
