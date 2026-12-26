
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = 4'sb1000 + s; assign e = 32'hfffffff8 + {{24{s[7]}}, s};
endmodule
