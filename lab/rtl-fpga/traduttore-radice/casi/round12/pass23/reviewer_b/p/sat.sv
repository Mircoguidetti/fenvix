module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic signed [8:0] s; assign s=sa+sb; assign y=s[8]!=s[7]?(s[8]?-128:127):s; logic signed [31:0] t; assign t=sa+sb; assign r=t>127?64'd127:t<-128?-64'sd128:64'(t);

endmodule
