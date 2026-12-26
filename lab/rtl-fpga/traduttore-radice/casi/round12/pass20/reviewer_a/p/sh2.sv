
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [63:0] k = {w, a, b, 16'b0}; assign o = a << k; assign e = k > 31 ? 0 : a << k[4:0];
endmodule
