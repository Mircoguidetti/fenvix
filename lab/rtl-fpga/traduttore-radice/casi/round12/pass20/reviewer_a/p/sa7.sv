
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic signed [7:0] x; assign x = a; assign o = x | 8'sh0; assign e = {{24{a[7]}}, a};
endmodule
