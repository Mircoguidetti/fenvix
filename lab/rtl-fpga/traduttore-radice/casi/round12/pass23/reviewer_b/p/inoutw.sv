module c(inout [3:0] p, input en, input [3:0] d); assign p=en?d:4'bz; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [3:0] bs; c u(bs,a[0],a[4:1]); c v(bs,!a[0],b[4:1]); assign y=bs; assign r=a[0]?a[4:1]:b[4:1];

endmodule
