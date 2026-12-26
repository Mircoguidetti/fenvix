
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic signed [69:0] x, y; assign x = {s, w, w[29:0]}; assign y = {q, w, w[29:0]}; assign o = x < y; assign e = s < q;
endmodule
