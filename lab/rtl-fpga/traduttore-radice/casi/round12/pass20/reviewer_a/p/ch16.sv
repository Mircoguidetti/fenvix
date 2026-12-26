
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = $signed({1'b0, a}) * s; wire signed [31:0] x = {24'b0, a}, y = s; assign e = x * y;
endmodule
