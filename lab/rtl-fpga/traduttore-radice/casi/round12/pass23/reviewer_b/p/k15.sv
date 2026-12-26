module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam int Z[2][3]='{'{1,2,3},'{4,5,6}}; localparam int S=Z[1][2]*Z[0][1]; localparam int Q[3]=Z[1]; assign y={8'(S),8'(Q[0]),8'(Z[i[0]][j[1:0]%3])}; assign r={8'd12,8'd4,8'(1+3*i[0]+j[1:0]%3)};

endmodule
