module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [7:0] tr; assign tr=a[0]?b:8'hzz; assign y=tr[j]; assign r=a[0]&b[j];

endmodule
