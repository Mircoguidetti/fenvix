module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam logic [3:0] T[3]='{9,8,7}; localparam S=T.sum()+0; assign y=S; assign r=8;

endmodule
