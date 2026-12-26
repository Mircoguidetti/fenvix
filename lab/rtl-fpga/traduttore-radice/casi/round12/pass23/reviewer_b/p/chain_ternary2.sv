module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
assign y= a[0]?1:a[1]?-1:a[2]?8'sd3:4'sd15; assign r=a[0]?64'd1:a[1]?64'hffffffffffffffff:a[2]?64'd3:64'hffffffffffffffff;

endmodule
