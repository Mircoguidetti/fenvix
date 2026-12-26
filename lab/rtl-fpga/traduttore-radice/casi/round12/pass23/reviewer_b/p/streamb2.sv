module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [31:0] q; assign q={<<byte{w}}; assign y=q; assign r={w[7:0],w[15:8],w[23:16],w[31:24]}; 

endmodule
