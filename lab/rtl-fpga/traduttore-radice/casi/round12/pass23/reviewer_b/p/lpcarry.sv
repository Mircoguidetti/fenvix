module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam P=4'd15+4'd1, Q=4'd15+1, R=3'd7<<1; assign y={16'(P),16'(Q),16'(R)}; assign r={16'd0,16'd16,16'd6};

endmodule
