
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [8:0] y = {a + b}; assign o = y; wire [7:0] z = a + b; assign e = z;
endmodule
