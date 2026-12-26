
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic signed [1:0][3:0] m; assign m = a; assign o = m; assign e = {{24{a[7]}}, a};
endmodule
