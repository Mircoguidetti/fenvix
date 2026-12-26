module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam A=2**-1, B=(-1)**-1, C=(-1)**-2, D=3**4, E=1**-5; localparam [63:0] F2=2**40, G=64'd2**40, H=1<<33; assign y={4'(A),4'(B),4'(C),8'(D),4'(E),1'(F2!=0),8'(G>>36),4'(H)}; assign r={4'd0,4'hf,4'd1,8'd81,4'd1,1'b1,8'd16,4'd0};

endmodule
