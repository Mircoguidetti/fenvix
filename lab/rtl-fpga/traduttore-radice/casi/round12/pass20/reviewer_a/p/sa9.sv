
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic signed [7:0] x; assign x = a; assign o = c ? x : 0; assign e = c ? {{24{a[7]}}, a} : 0;
endmodule
