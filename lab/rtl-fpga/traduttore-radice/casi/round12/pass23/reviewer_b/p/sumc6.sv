module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam logic [3:0] T[3]='{9,8,7}; localparam logic [7:0] S=T.xor(), U=T.or(); localparam int M=T.sum() with (int'(item)); assign y={S,U,8'(M)}; assign r={8'd6,8'd15,8'd24};

endmodule
