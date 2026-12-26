module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
let mx(x,z)=(x>z)?x:z; assign y=mx(a,b)+mx(i,j); assign r=(a>b?a:b)+(i>j?i:j);

endmodule
