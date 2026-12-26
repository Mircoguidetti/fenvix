module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] q, p;
always @(posedge clk) begin q <= a; q[i] <= b[0]; q[j] <= b[1]; if (b[7]) q[3:0] <= 5; end
always @(posedge clk) begin logic [7:0] t; t=a; t[i]=b[0]; t[j]=b[1]; if (b[7]) t[3:0]=5; p<=t; end
assign y=q; assign r=p;

endmodule
