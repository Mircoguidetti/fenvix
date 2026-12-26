
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic signed [7:0] x; always_comb begin x = s; x %= 3; o = x; end wire signed [31:0] z = s; assign e = z % 3;
endmodule
