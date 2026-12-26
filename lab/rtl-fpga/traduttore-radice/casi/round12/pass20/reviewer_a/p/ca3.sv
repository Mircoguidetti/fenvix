
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = signed'(a) >>> 2; assign e = $signed({{24{a[7]}}, a}) >>> 2;
endmodule
