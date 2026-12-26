module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
assign y = $signed(sa >>> i); logic signed [63:0] q; assign q=sa; assign r = q>>>i;

endmodule
