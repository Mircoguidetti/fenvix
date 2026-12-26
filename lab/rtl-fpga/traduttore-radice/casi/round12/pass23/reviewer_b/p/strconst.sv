module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam string S="abc"; localparam int L=S.len(); localparam [7:0] C=S[1]; localparam string U={S,"de"}; assign y={8'(L),C,8'(U.len()),U[4]}; assign r={8'd3,"b",8'd5,"e"};

endmodule
