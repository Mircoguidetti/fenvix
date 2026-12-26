
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [69:0] x; assign x = {w, w, 6'h3f}; assign o = x > {38'h0, w}; assign e = w != 0;
endmodule
