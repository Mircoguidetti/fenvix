
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam J = 8'd255 + 8'd1 >> 1; assign o = J; assign e = 0;
endmodule
