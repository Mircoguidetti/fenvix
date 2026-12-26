module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam int T[4]='{4{7}}; localparam int U[2][2]='{2{'{1,2}}}; assign y={8'(T[3]),8'(U[1][1]),8'(U[0][0])}; assign r=24'h070201;

endmodule
