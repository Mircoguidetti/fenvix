module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [95:0] am={w[31:2],62'b0,i,1'b0}; assign y = {a,b} >> am; assign r= w[31:2]!=0?0: {a,b}>>{i,1'b0};

endmodule
