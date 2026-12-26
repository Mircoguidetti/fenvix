module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
assign y={c1,c2}; logic [15:0] c1; logic [7:0] c2; assign c1=i[0]?'1:b; assign c2=i[1]?~a:'0; assign r={i[0]?16'hffff:{8'b0,b},i[1]?~a:8'd0};

endmodule
