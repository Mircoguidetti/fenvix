module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam [63:0] A=1<<35, B=64'd1<<35, C=32'hffffffff>>32, D=1<<32; assign y={8'(A>>32),8'(B>>32),8'(C),8'(D)}; assign r={8'd8,8'd8,8'd0,8'd0};

endmodule
