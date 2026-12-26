module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire (strong0,strong1) [7:0] q=a; wire [7:0] z=q; supply1 s1; assign y=z&{8{s1}}; assign r=a;

endmodule
