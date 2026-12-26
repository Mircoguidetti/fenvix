
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [7:0] x; assign x[3:0] = a[3:0], x[7:4] = b[3:0]; assign o = x; assign e = {b[3:0], a[3:0]};
endmodule
