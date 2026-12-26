module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] t,q,p,u;
always @(posedge clk) begin t=a; if (b[0]) t=t+1; q<=t; t=t^b; u<=t; end
always @(posedge clk) p<= a+b[0];
assign y=q; assign r=p;

endmodule
