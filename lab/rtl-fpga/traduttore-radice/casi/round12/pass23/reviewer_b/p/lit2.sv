module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam logic [6:0] C=7'b1010_101; assign y={12'hz3f^12'h0, 8'o17, 'o17, 4'd?}; assign r=0;

endmodule
