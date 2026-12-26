
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [31:0] p = (w * w) >> 32; assign o = p; assign e = 0;
endmodule
