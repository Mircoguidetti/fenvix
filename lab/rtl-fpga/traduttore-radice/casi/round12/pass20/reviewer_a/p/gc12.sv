
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam signed [3:0] K = -3; localparam [7:0] J = K + 4'd0; assign o = J; assign e = 13;
endmodule
