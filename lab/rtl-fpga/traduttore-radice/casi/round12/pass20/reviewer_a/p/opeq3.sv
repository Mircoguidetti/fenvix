
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic signed [7:0] x; always_comb begin x = s; x /= 8'd3; o = x; end wire signed [7:0] z = {1'b0, s} / 9'd3; assign e = z;
endmodule
