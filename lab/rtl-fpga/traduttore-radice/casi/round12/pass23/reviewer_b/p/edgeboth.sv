module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] q,p1,p2; always @(posedge clk or negedge clk) q<=q+a; always @(clk) p1<=p1+a; assign y=q; assign r=p1;

endmodule
