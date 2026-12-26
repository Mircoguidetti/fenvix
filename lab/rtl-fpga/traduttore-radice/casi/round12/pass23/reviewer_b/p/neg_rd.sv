module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic signed [3:0] s; assign s={1'b0,a[2:0]};
assign y=b[s -: 1]; assign r=b[a[2:0]];

endmodule
