module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [2:0] s; logic e; always_ff @(posedge clk) s<={s[1:0],a[0]}; assign e=s[1]&~s[2]; logic x1,x2,x3; always_ff @(posedge clk) {x3,x2,x1}<={x2,x1,a[0]}; assign y=e; assign r=x2&!x3;

endmodule
