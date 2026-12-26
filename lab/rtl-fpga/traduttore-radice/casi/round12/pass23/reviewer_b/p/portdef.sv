module c(input [3:0] a, input [3:0] b=4'd7, output [3:0] y); assign y=a+b; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [3:0] p,q; c u(.a(a[3:0]),.y(p)); c v(a[3:0],b[3:0],q); assign y={p,q}; assign r={4'(a+7),4'(a+b)};

endmodule
