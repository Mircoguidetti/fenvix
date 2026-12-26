module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [31:0] t; assign t=w*a; logic [63:0] u; assign u=64'(w*a); assign y=u; assign r=t; 

endmodule
