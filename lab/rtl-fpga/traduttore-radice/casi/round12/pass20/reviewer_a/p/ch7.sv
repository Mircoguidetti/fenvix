
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = (a + b > 8'd200); wire [7:0] z = a + b; assign e = z > 200;
endmodule
