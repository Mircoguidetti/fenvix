
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam [2:0] K = 7; localparam [7:0] J = K + 3'd2 > 8 ? 1 : 2; assign o = J; assign e = 1;
endmodule
