module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire signed [3:0] k=sa[3:0]; assign y=w<<k; assign r=w<<sa[3:0];

endmodule
