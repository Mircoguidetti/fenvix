module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [7:0] G; assign G=b; generate if (1) begin: H wire [7:0] G; assign G=a; if (1) begin assign y=G; end end endgenerate assign r=a;

endmodule
